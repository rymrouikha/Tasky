-- Tasky: initial Supabase schema.
--
-- Columns mirror the models' toMap() (lib/data/models/) in snake_case:
--   * ids are text (seed ids such as 'u_me'; a signed-up user's id is
--     auth.uid()::text);
--   * dates are bigint milliseconds since epoch;
--   * enums are text (their Dart .name);
--   * lists and maps (skills, portfolio, badges) are jsonb.
--
-- Row-level security is ON for every table: the app only uses the
-- publishable key, so these policies are the server-side rules. Business
-- rules that need several rows (accepting an applicant, review reveal...)
-- are still done by the repositories; see supabase/README.md.

-- ---------------------------------------------------------------------------
-- Helpers
-- ---------------------------------------------------------------------------

-- The signed-in user's id as stored in our tables.
create or replace function public.current_user_id()
returns text
language sql
stable
as $$ select auth.uid()::text $$;

-- ---------------------------------------------------------------------------
-- Tables
-- ---------------------------------------------------------------------------

create table public.users (
  id            text primary key default gen_random_uuid()::text,
  phone         text not null,                -- private, see public_profiles
  name          text not null,
  city          text not null,
  bio           text not null default '',
  avatar_asset  text,
  telegram      text,                         -- private, see public_profiles
  skills        jsonb not null default '[]',  -- TaskCategory names
  custom_tags   jsonb not null default '[]',
  portfolio     jsonb not null default '[]',  -- [{id, title, imageAsset}]
  verifications jsonb not null default '{}',  -- {BadgeType: VerificationStatus}
  rejections    jsonb not null default '{}',  -- {BadgeType: VerificationRejection}
  is_deleted    boolean not null default false,
  constraint users_custom_tags_max check (jsonb_array_length(custom_tags) <= 5),
  constraint users_portfolio_max check (jsonb_array_length(portfolio) <= 6)
);

create table public.tasks (
  id                   text primary key default gen_random_uuid()::text,
  owner_id             text not null references public.users (id),
  title                text not null check (length(trim(title)) > 0),
  description          text not null,
  category             text not null,
  budget               integer not null check (budget >= 0),
  deadline             bigint not null,
  mode                 text not null,
  created_at           bigint not null,
  city                 text,
  status               text not null default 'open',
  assigned_provider_id text references public.users (id),
  direct_request_to_id text references public.users (id),
  provider_marked_done boolean not null default false,
  cancel_reason        text
);
create index tasks_owner_idx on public.tasks (owner_id);
create index tasks_status_idx on public.tasks (status, created_at desc);

create table public.applications (
  id           text primary key default gen_random_uuid()::text,
  task_id      text not null references public.tasks (id) on delete cascade,
  applicant_id text not null references public.users (id),
  message      text not null check (length(trim(message)) > 0),
  created_at   bigint not null,
  status       text not null default 'pending',
  unique (task_id, applicant_id)
);
create index applications_applicant_idx on public.applications (applicant_id);

create table public.reviews (
  id          text primary key default gen_random_uuid()::text,
  task_id     text not null references public.tasks (id) on delete cascade,
  author_id   text not null references public.users (id),
  target_id   text not null references public.users (id),
  target_role text not null,
  rating      integer not null check (rating between 1 and 5),
  comment     text not null default '',
  created_at  bigint not null,
  task_title  text,
  unique (task_id, author_id),
  check (author_id <> target_id)
);
create index reviews_target_idx on public.reviews (target_id, target_role);

-- One chat per task (between the owner and the assigned provider).
create table public.messages (
  id        text primary key default gen_random_uuid()::text,
  task_id   text not null references public.tasks (id) on delete cascade,
  sender_id text not null references public.users (id),
  text      text not null check (length(trim(text)) > 0),
  sent_at   bigint not null
);
create index messages_task_idx on public.messages (task_id, sent_at);

-- When each participant last opened a chat (unread counts).
create table public.chat_reads (
  task_id      text not null references public.tasks (id) on delete cascade,
  user_id      text not null references public.users (id),
  last_read_at bigint not null,
  primary key (task_id, user_id)
);

create table public.notifications (
  id         text primary key default gen_random_uuid()::text,
  user_id    text not null references public.users (id),
  type       text not null,
  created_at bigint not null,
  task_id    text,
  task_title text,
  actor_name text,
  is_read    boolean not null default false
);
create index notifications_user_idx on public.notifications (user_id, created_at desc);

create table public.reports (
  id          text primary key default gen_random_uuid()::text,
  reporter_id text not null references public.users (id),
  target_type text not null,
  target_id   text not null,
  reason      text not null,
  note        text not null default '',
  created_at  bigint not null
);

create table public.blocks (
  blocker_id text not null references public.users (id),
  blocked_id text not null references public.users (id),
  primary key (blocker_id, blocked_id),
  check (blocker_id <> blocked_id)
);

-- Push notifications (FCM): one row per device token.
create table public.device_tokens (
  token      text primary key,
  user_id    text not null references public.users (id) on delete cascade,
  updated_at bigint not null
);
create index device_tokens_user_idx on public.device_tokens (user_id);

-- No policies on purpose: the app only goes through the two functions below,
-- and the send-push Edge Function reads the table with the service role.
alter table public.device_tokens enable row level security;

-- Attaches this device's token to the signed-in user (moves it if another
-- account used the same phone before).
create or replace function public.register_device_token(p_token text)
returns void
language sql
security definer
set search_path = public
as $$
  insert into public.device_tokens (token, user_id, updated_at)
  values (p_token, public.current_user_id(),
          (extract(epoch from now()) * 1000)::bigint)
  on conflict (token) do update
    set user_id = excluded.user_id, updated_at = excluded.updated_at;
$$;

-- Called on sign-out so the phone stops receiving this user's pushes.
create or replace function public.unregister_device_token(p_token text)
returns void
language sql
security definer
set search_path = public
as $$
  delete from public.device_tokens
  where token = p_token and user_id = public.current_user_id();
$$;

revoke execute on function public.register_device_token(text) from public, anon;
grant execute on function public.register_device_token(text) to authenticated;
revoke execute on function public.unregister_device_token(text) from public, anon;
grant execute on function public.unregister_device_token(text) to authenticated;

-- ---------------------------------------------------------------------------
-- Privacy: other people's profiles without phone / telegram
-- ---------------------------------------------------------------------------

-- Runs with the owner's rights (not the caller's), so it can show every
-- profile while the users table itself only shows your own row. phone is ''
-- and rejections are empty so AppUser.fromMap still works; telegram is left
-- out (null).
create view public.public_profiles as
select id, ''::text as phone, name, city, bio, avatar_asset, skills,
       custom_tags, portfolio, verifications, '{}'::jsonb as rejections,
       is_deleted
from public.users;

-- Contact details of the other participant of an ASSIGNED task, only for
-- the task's owner or its provider (UserRepository.contactLinksFor).
create or replace function public.contact_links(p_task_id text)
returns table (user_id text, phone text, telegram text)
language sql
stable
security definer
set search_path = public
as $$
  select u.id, u.phone, u.telegram
  from public.tasks t
  join public.users u
    on u.id = case when t.owner_id = public.current_user_id()
                   then t.assigned_provider_id
                   else t.owner_id end
  where t.id = p_task_id
    and t.status in ('assigned', 'completed')
    and public.current_user_id() in (t.owner_id, t.assigned_provider_id);
$$;

-- ---------------------------------------------------------------------------
-- Row-level security
-- ---------------------------------------------------------------------------

alter table public.users enable row level security;
alter table public.tasks enable row level security;
alter table public.applications enable row level security;
alter table public.reviews enable row level security;
alter table public.messages enable row level security;
alter table public.chat_reads enable row level security;
alter table public.notifications enable row level security;
alter table public.reports enable row level security;
alter table public.blocks enable row level security;

-- users: you read and write only your own full row.
create policy users_select_own on public.users
  for select to authenticated using (id = public.current_user_id());
create policy users_insert_own on public.users
  for insert to authenticated with check (id = public.current_user_id());
create policy users_update_own on public.users
  for update to authenticated using (id = public.current_user_id());

-- tasks: public tasks are visible to everyone signed in; a direct request
-- only to its client and its provider.
create policy tasks_select on public.tasks
  for select to authenticated using (
    direct_request_to_id is null
    or public.current_user_id() in (owner_id, direct_request_to_id, assigned_provider_id)
  );
create policy tasks_insert_own on public.tasks
  for insert to authenticated with check (owner_id = public.current_user_id());
create policy tasks_update_participants on public.tasks
  for update to authenticated using (
    public.current_user_id() in (owner_id, assigned_provider_id, direct_request_to_id)
  );

-- applications: the applicant and the task's owner.
create policy applications_select on public.applications
  for select to authenticated using (
    applicant_id = public.current_user_id()
    or exists (select 1 from public.tasks t
               where t.id = task_id and t.owner_id = public.current_user_id())
  );
create policy applications_insert_own on public.applications
  for insert to authenticated with check (applicant_id = public.current_user_id());
create policy applications_update_task_owner on public.applications
  for update to authenticated using (
    exists (select 1 from public.tasks t
            where t.id = task_id and t.owner_id = public.current_user_id())
  );

-- reviews: readable by everyone signed in; written by their author on a
-- task they took part in.
create policy reviews_select on public.reviews
  for select to authenticated using (true);
create policy reviews_insert_author on public.reviews
  for insert to authenticated with check (
    author_id = public.current_user_id()
    and exists (select 1 from public.tasks t
                where t.id = task_id
                  and t.status = 'completed'
                  and public.current_user_id() in (t.owner_id, t.assigned_provider_id))
  );

-- messages: only the two participants of the task.
create policy messages_select_participants on public.messages
  for select to authenticated using (
    exists (select 1 from public.tasks t
            where t.id = task_id
              and public.current_user_id() in (t.owner_id, t.assigned_provider_id))
  );
create policy messages_insert_participants on public.messages
  for insert to authenticated with check (
    sender_id = public.current_user_id()
    and exists (select 1 from public.tasks t
                where t.id = task_id
                  and public.current_user_id() in (t.owner_id, t.assigned_provider_id))
  );

create policy chat_reads_own on public.chat_reads
  for all to authenticated
  using (user_id = public.current_user_id())
  with check (user_id = public.current_user_id());

-- notifications: you read and mark your own. Anyone signed in may create
-- one for someone else (the in-memory backend does the same); move this to
-- database triggers later.
create policy notifications_select_own on public.notifications
  for select to authenticated using (user_id = public.current_user_id());
create policy notifications_update_own on public.notifications
  for update to authenticated using (user_id = public.current_user_id());
create policy notifications_insert on public.notifications
  for insert to authenticated with check (true);

-- reports: write-only for the reporter; the team reads them in the
-- dashboard.
create policy reports_insert_own on public.reports
  for insert to authenticated with check (reporter_id = public.current_user_id());

-- blocks: you manage your own list and can see who blocked you (needed to
-- hide each other).
create policy blocks_select on public.blocks
  for select to authenticated using (
    public.current_user_id() in (blocker_id, blocked_id)
  );
create policy blocks_insert_own on public.blocks
  for insert to authenticated with check (blocker_id = public.current_user_id());
create policy blocks_delete_own on public.blocks
  for delete to authenticated using (blocker_id = public.current_user_id());

-- ---------------------------------------------------------------------------
-- Grants (Supabase roles)
-- ---------------------------------------------------------------------------

revoke all on public.public_profiles from anon;
grant select on public.public_profiles to authenticated;
revoke execute on function public.contact_links(text) from public, anon;
grant execute on function public.contact_links(text) to authenticated;

-- Realtime for the chat (MessageRepository.watchMessages).
do $$
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
    alter publication supabase_realtime add table public.messages;
  end if;
end $$;


-- Number of applications of a task, for everyone who can see the task.
-- The applications policy only shows people their own rows, so the count
-- needs this function (security definer) to be correct for providers.
create or replace function public.application_count(p_task_id text)
returns integer
language sql
stable
security definer
set search_path = public
as $$
  select count(*)::integer
  from public.applications a
  join public.tasks t on t.id = a.task_id
  where a.task_id = p_task_id
    and (
      t.direct_request_to_id is null
      or public.current_user_id() in (
        t.owner_id, t.direct_request_to_id, t.assigned_provider_id
      )
    );
$$;

revoke execute on function public.application_count(text) from public, anon;
grant execute on function public.application_count(text) to authenticated;
