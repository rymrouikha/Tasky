import { createClient } from "npm:@supabase/supabase-js@2";

type Row = {
  user_id: string;
  type: string;
  task_id: string | null;
  task_title: string | null;
  actor_name: string | null;
};

function body(n: Row): string {
  const actor = n.actor_name ?? "Quelqu'un";
  const task = n.task_title ?? "une mission";
  switch (n.type) {
    case "newApplication": return `${actor} a postulé à « ${task} ».`;
    case "applicationAccepted": return `Votre candidature pour « ${task} » a été acceptée.`;
    case "applicationNotSelected": return `Votre candidature pour « ${task} » n'a pas été retenue.`;
    case "directRequest": return `${actor} vous a envoyé une demande directe pour « ${task} ».`;
    case "directRequestAccepted": return `${actor} a accepté votre demande pour « ${task} ».`;
    case "taskMarkedDone": return `${actor} a marqué « ${task} » comme terminée.`;
    case "taskCancelled": return `« ${task} » a été annulée.`;
    case "reviewReminder": return `Pensez à noter ${actor} pour « ${task} ».`;
    case "deadlineReminder": return `« ${task} » arrive à échéance.`;
    case "unansweredApplications": return `Des candidatures attendent votre réponse pour « ${task} ».`;
    default: return "Nouvelle notification";
  }
}

const enc = new TextEncoder();

function b64url(data: Uint8Array | string): string {
  const bytes = typeof data === "string" ? enc.encode(data) : data;
  let bin = "";
  for (const b of bytes) bin += String.fromCharCode(b);
  return btoa(bin).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
}

// Google OAuth access token from the Firebase service account (JWT bearer).
async function accessToken(account: { client_email: string; private_key: string }) {
  const now = Math.floor(Date.now() / 1000);
  const header = b64url(JSON.stringify({ alg: "RS256", typ: "JWT" }));
  const claims = b64url(JSON.stringify({
    iss: account.client_email,
    scope: "https://www.googleapis.com/auth/firebase.messaging",
    aud: "https://oauth2.googleapis.com/token",
    iat: now,
    exp: now + 3600,
  }));
  const pem = account.private_key.replace(/-----[^-]+-----/g, "").replace(/\s/g, "");
  const der = Uint8Array.from(atob(pem), (c) => c.charCodeAt(0));
  const key = await crypto.subtle.importKey(
    "pkcs8", der, { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" }, false, ["sign"],
  );
  const signature = new Uint8Array(
    await crypto.subtle.sign("RSASSA-PKCS1-v1_5", key, enc.encode(`${header}.${claims}`)),
  );
  const res = await fetch("https://oauth2.googleapis.com/token", {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({
      grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer",
      assertion: `${header}.${claims}.${b64url(signature)}`,
    }),
  });
  if (!res.ok) throw new Error(`token ${res.status}: ${await res.text()}`);
  return (await res.json()).access_token as string;
}

Deno.serve(async (req) => {
  // Only our database webhook knows this secret.
  if (req.headers.get("x-webhook-secret") !== Deno.env.get("WEBHOOK_SECRET")) {
    return new Response("forbidden", { status: 403 });
  }
  const payload = await req.json();
  if (payload.type !== "INSERT" || payload.table !== "notifications") {
    return new Response("ignored");
  }
  const n = payload.record as Row;

  const supabase = createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
  );
  const { data: devices, error } = await supabase
    .from("device_tokens").select("token").eq("user_id", n.user_id);
  if (error) return new Response(error.message, { status: 500 });
  if (!devices?.length) return new Response("no devices");

  const account = JSON.parse(Deno.env.get("FIREBASE_SERVICE_ACCOUNT")!);
  const bearer = await accessToken(account);
  const url = `https://fcm.googleapis.com/v1/projects/${account.project_id}/messages:send`;

  let sent = 0;
  for (const { token } of devices) {
    const res = await fetch(url, {
      method: "POST",
      headers: { Authorization: `Bearer ${bearer}`, "Content-Type": "application/json" },
      body: JSON.stringify({
        message: {
          token,
          notification: { title: "Tasky", body: body(n) },
          data: { type: n.type, ...(n.task_id ? { taskId: n.task_id } : {}) },
          android: { priority: "HIGH" },
        },
      }),
    });
    if (res.ok) {
      sent++;
    } else {
      const text = await res.text();
      // Uninstalled app or expired token: forget it.
      if (res.status === 404 || text.includes("UNREGISTERED")) {
        await supabase.from("device_tokens").delete().eq("token", token);
      } else {
        console.error("FCM error", res.status, text);
      }
    }
  }
  return new Response(`sent ${sent}`);
});