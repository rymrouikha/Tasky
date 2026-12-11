-- Tasky: free "SMS" for development and demos (optional).
--
-- Supabase needs a paid SMS provider to text real codes. Instead, this
-- Send SMS auth hook (available on the Free plan) STORES each code in
-- public.dev_sms_codes, where the team reads it in the dashboard (Table
-- Editor). Nothing is sent, so real users cannot sign in while it is on.
--
-- To use it: run this file, then Authentication -> Hooks -> Send SMS hook ->
-- Postgres function public.dev_send_sms. Turn the hook off (and use a real
-- provider) before a real launch. Test phone numbers with fixed codes
-- (Authentication -> Sign In / Providers -> Phone) work with or without it.

create table public.dev_sms_codes (
  id         bigint generated always as identity primary key,
  phone      text not null,
  otp        text not null,
  created_at timestamptz not null default now()
);

-- Never readable from the app: RLS on, and the only policy is for the Auth
-- service's role.
alter table public.dev_sms_codes enable row level security;
revoke all on table public.dev_sms_codes from anon, authenticated;
grant insert on table public.dev_sms_codes to supabase_auth_admin;
create policy dev_sms_codes_auth_insert on public.dev_sms_codes
  for insert to supabase_auth_admin with check (true);

-- event = {"user": {"phone": "+213...", ...}, "sms": {"otp": "123456"}}
create or replace function public.dev_send_sms(event jsonb)
returns jsonb
language plpgsql
set search_path = public
as $$
begin
  insert into public.dev_sms_codes (phone, otp)
  values (event -> 'user' ->> 'phone', event -> 'sms' ->> 'otp');
  return '{}'::jsonb;
end;
$$;

grant usage on schema public to supabase_auth_admin;
grant execute on function public.dev_send_sms(jsonb) to supabase_auth_admin;
revoke execute on function public.dev_send_sms(jsonb) from public, anon, authenticated;
