# Supabase backend

Tasky uses **Supabase for all app data and sign-in**. Firebase is only used
for push notifications (FCM).

## Set up a project (once)

1. Create a project on supabase.com (the free plan is enough).
2. **SQL Editor:** run `migrations/20261210000000_init.sql`. It creates the
   tables, row-level security rules, the `public_profiles` view and the
   `contact_links()` function.
3. **SQL Editor:** run `seed.sql` to load the demo data. Running it twice is
   harmless.
4. **Authentication → Providers → Phone:** turn on phone sign-in (needed by
   `SupabaseAuthRepository`).
5. Copy `supabase.env.example.json` to `supabase.env.json` (git-ignored) and
   fill in the project URL and **publishable** key (Project Settings → API).
6. Start the app with `.\run.ps1`. That passes `BACKEND=supabase` and the two
   values to the app.

Never put the `service_role` key in the app or in git: it bypasses every
security rule.

## Regenerate the demo data

Seed dates are relative to the day the file is generated. Before a demo:

```
dart run tool/generate_supabase_seed.dart
```

## How the app talks to Supabase

- Columns are the models' `toMap()` keys in snake_case. Dates are `bigint`
  milliseconds, enums are text, and lists/maps are `jsonb`.
- Convert with `toRow(id, model.toMap())` and `fromRow(row)`
  (`lib/data/repositories/supabase/supabase_rows.dart`).
- Wrap every call in `guardSupabase(() async { ... })` so errors reach the
  screens as a `RepositoryException`.
- A signed-up user's id is `auth.uid()` as text. Seed users (`u_me`...) are
  demo rows without a login.

## Security rules (row-level security)

| Table | Who can read | Who can write |
|---|---|---|
| `users` | only your own row (with phone) | only your own row |
| `public_profiles` (view) | everyone signed in (no phone, no telegram) | — |
| `tasks` | everyone signed in; direct requests only for their two people | owner creates; owner/provider update |
| `applications` | the applicant and the task owner | applicant creates; owner updates |
| `reviews` | everyone signed in | the author, on a completed task they took part in |
| `messages`, `chat_reads` | the task owner and assigned provider | same |
| `notifications` | the receiver | anyone signed in creates; receiver marks read |
| `reports` | nobody (team reads in the dashboard) | the reporter |
| `blocks` | the blocker and the blocked person | the blocker |

Phone numbers are only shared through `contact_links(task_id)`: the other
participant's phone and Telegram, once the task is assigned.

These rules were tested on Postgres 16 (with small stand-ins for Supabase's
`auth.uid()` and roles). The migration and seed run cleanly, and forbidden
reads and writes are refused.

## Still to do (owners)

- **Feriel (auth, users):** phone OTP with `auth.signInWithOtp` /
  `verifyOTP`; create the `users` row with `id = auth.uid()`; read other
  people from `public_profiles`; use `contact_links()` for M3.
- **Rym (tasks, reviews):** the 14-day review reveal rule is still checked in
  the app; move it to a view or function later.
- **Maissa (applications, messages, notifications, safety):**
  `watchMessages` with Supabase Realtime (the migration adds `messages` to
  the realtime publication); unread counts from `chat_reads`; applicant
  counts for other people's tasks need a function, because row-level
  security hides those applications.
- Later: create notifications with database triggers instead of from the app.
