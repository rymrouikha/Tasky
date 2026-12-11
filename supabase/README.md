# Supabase backend

Tasky uses **Supabase for all app data and sign-in**. Firebase is only used
for push notifications (FCM).

## Set up a project (once)

1. Create a project on supabase.com (the free plan is enough).
2. **SQL Editor:** run `migrations/20261210000000_init.sql`. It creates the
   tables, row-level security rules, the `public_profiles` view and the
   `contact_links()` function.
3. **SQL Editor:** run `seed.sql` to load the demo data. Running it twice is
   harmless. With `BACKEND=supabase` the repositories still in memory use
   these seed users, so the seed is needed.
4. **SQL Editor:** run `migrations/20261212000000_auth_users.sql` (badge
   protection, `submit_verification()`, `delete_my_account()`,
   `user_stats()`, `review_is_revealed()`).
5. **Phone sign-in without paying for SMS** (Authentication → Sign In /
   Providers → Phone): turn on phone sign-in, then either
   - add **test phone numbers** with fixed codes, e.g. `213555000111=123456`
     (country code, no "+"). Supabase asks for an SMS provider first: fill in
     placeholder values, nothing is sent to test numbers; or
   - run `migrations/20261212000100_dev_sms_hook.sql`, then Authentication →
     Hooks → **Send SMS hook** → Postgres function `public.dev_send_sms`. Any
     number then works: read its code in Table Editor → `dev_sms_codes`. No
     real SMS is sent, so turn it off before a real launch.
6. Copy `supabase.env.example.json` to `supabase.env.json` (git-ignored) and
   fill in the project URL and **publishable** key (Project Settings → API).
7. Start the app with `.\run.ps1`. That passes `BACKEND=supabase` and the two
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

`users`: a trigger also makes `id`, `phone`, `verifications`, `rejections`
and `is_deleted` read-only for the app (badges are set by the team in the
dashboard), and a new row must use the phone number that received the code.

These rules are tested on a throwaway Postgres 16 (Docker), with small
stand-ins for Supabase's roles, `auth.uid()` and `auth.jwt()`:

```
bash supabase/tests/run_sql_checks.sh
```

## Still to do (owners)

- **Feriel (auth, users):** done (`SupabaseAuthRepository`,
  `SupabaseUserRepository`).
- **Rym (tasks, reviews):** the 14-day review reveal rule exists in SQL as
  `review_is_revealed(task_id, target_id, created_at)` (used by
  `user_stats()`); reviews can use it too.
- **Maissa (applications, messages, notifications, safety):** done
  (`SupabaseApplicationRepository`, `SupabaseMessageRepository`,
  `SupabaseNotificationRepository`, `SupabaseSafetyRepository`).
  `watchMessages` uses Supabase Realtime (the migration adds `messages` to
  the realtime publication); unread counts come from `chat_reads`;
  `application_counts(text[])` (migration `20261212000200`) returns the
  counts for a page of tasks, because row-level security hides other
  people's applications. They are not wired in `AppRepositories.supabase`
  yet: the task and review repositories are still in memory, so their ids
  do not exist in the Supabase tables.
- Later: create notifications with database triggers instead of from the app.
