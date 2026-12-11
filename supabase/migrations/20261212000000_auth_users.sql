-- Tasky: auth and users (Feriel).
--
-- Runs AFTER 20261210000000_init.sql. Adds:
--   1. a guard on public.users so the app cannot give itself badges, change
--      its phone or id, or "undelete" itself;
--   2. submit_verification(), delete_my_account() and user_stats(), the
--      server-side rules of UserRepository / AuthRepository;
--   3. review_is_revealed(), the 14-day review reveal rule, shared with the
--      reviews code.
--
-- Errors use SQLSTATE codes that guardSupabase maps to the same
-- RepositoryException types as the in-memory backend:
--   42501 -> notAllowed, 22023 -> invalidInput, P0002 -> notFound,
--   P0001 (plain "raise exception") -> invalidState.

-- ---------------------------------------------------------------------------
-- 1. users: columns the app may not set
-- ---------------------------------------------------------------------------

-- users_update_own lets a user update their own row, but RLS cannot limit
-- WHICH columns. This trigger does: for the app's roles (authenticated,
-- anon) id, phone, verifications, rejections and is_deleted are read-only.
-- Functions below are SECURITY DEFINER, so inside them current_user is the
-- function owner and they may change those columns; so may the team in the
-- dashboard (badge review).
create or replace function public.users_guard_columns()
returns trigger
language plpgsql
set search_path = public
as $$
declare
  -- The number Supabase Auth verified, e.g. '213555123456' -> '555123456'.
  auth_phone text := regexp_replace(
    coalesce(auth.jwt() ->> 'phone', ''), '\D', '', 'g');
begin
  if current_user not in ('authenticated', 'anon') then
    return new;
  end if;

  if tg_op = 'INSERT' then
    if new.verifications <> '{}'::jsonb
       or new.rejections <> '{}'::jsonb
       or new.is_deleted then
      raise exception 'A new account starts without badges.'
        using errcode = '42501';
    end if;
    if auth_phone !~ '^213\d{9}$' or new.phone <> substr(auth_phone, 4) then
      raise exception 'The phone must be the verified sign-in number.'
        using errcode = '42501';
    end if;
    return new;
  end if;

  -- UPDATE
  if old.is_deleted then
    raise exception 'This account was deleted.' using errcode = '42501';
  end if;
  if new.id is distinct from old.id
     or new.phone is distinct from old.phone
     or new.verifications is distinct from old.verifications
     or new.rejections is distinct from old.rejections
     or new.is_deleted is distinct from old.is_deleted then
    raise exception 'id, phone, badges and deletion cannot be changed here.'
      using errcode = '42501';
  end if;
  return new;
end;
$$;

create trigger users_guard_columns
  before insert or update on public.users
  for each row execute function public.users_guard_columns();

-- One account per number, like InMemoryAuthRepository.completeRegistration
-- ("This number already has an account" -> 23505 -> invalidState). Deleted
-- accounts have phone '' and are left out.
create unique index users_phone_unique on public.users (phone)
  where phone <> '';

-- ---------------------------------------------------------------------------
-- 2. Review reveal rule (shared with reviews, Rym)
-- ---------------------------------------------------------------------------

-- Same rule as InMemoryDatabase.isRevealed: a review is public once the
-- person it is about reviewed the same task too, or once 14 days have passed
-- since it was written (>= 14 days, dates in epoch milliseconds).
create or replace function public.review_is_revealed(
  p_task_id text,
  p_target_id text,
  p_created_at bigint
)
returns boolean
language sql
stable
set search_path = public
as $$
  select exists (
           select 1 from public.reviews o
           where o.task_id = p_task_id and o.author_id = p_target_id
         )
      or (extract(epoch from now()) * 1000)::bigint - p_created_at
           >= 14::bigint * 24 * 60 * 60 * 1000;
$$;

-- ---------------------------------------------------------------------------
-- 3. Stats (UserRepository.statsFor / statsForMany)
-- ---------------------------------------------------------------------------

-- Same numbers as InMemoryDatabase.statsOf, for every id that exists (the
-- app throws notFound for a missing one). SECURITY DEFINER because it must
-- count completed direct requests, which RLS hides from other people.
create or replace function public.user_stats(ids text[])
returns table (
  user_id text,
  provider_average double precision,
  provider_count integer,
  client_average double precision,
  client_count integer,
  tasks_completed_as_provider integer,
  tasks_completed_as_client integer
)
language sql
stable
security definer
set search_path = public
as $$
  with visible as (
    select r.target_id, r.target_role, r.rating
    from public.reviews r
    where r.target_id = any (ids)
      and public.review_is_revealed(r.task_id, r.target_id, r.created_at)
  ),
  ratings as (
    select target_id,
           target_role,
           sum(rating)::double precision / count(*) as average,
           count(*)::integer as n
    from visible
    group by target_id, target_role
  )
  select u.id,
         coalesce(p.average, 0),
         coalesce(p.n, 0),
         coalesce(c.average, 0),
         coalesce(c.n, 0),
         (select count(*)::integer from public.tasks t
          where t.status = 'completed' and t.assigned_provider_id = u.id),
         (select count(*)::integer from public.tasks t
          where t.status = 'completed' and t.owner_id = u.id
            and t.assigned_provider_id is not null)
  from public.users u
  left join ratings p on p.target_id = u.id and p.target_role = 'asProvider'
  left join ratings c on c.target_id = u.id and c.target_role = 'asClient'
  where u.id = any (ids);
$$;

-- ---------------------------------------------------------------------------
-- 4. Badge verification (UserRepository.submitVerification)
-- ---------------------------------------------------------------------------

-- Same rules and order as InMemoryUserRepository.submitVerification. Works
-- on the signed-in user only. The photo / e-mail is not stored: the team
-- reviews requests outside the app and sets 'verified' or 'rejected'.
create or replace function public.submit_verification(
  p_type text,
  p_method text default null,
  p_university_email text default null
)
returns public.users
language plpgsql
security definer
set search_path = public
as $$
declare
  me public.users;
  chosen text;
  status text;
begin
  select * into me from public.users
  where id = public.current_user_id()
  for update;
  if not found then
    raise exception 'User not found.' using errcode = 'P0002';
  end if;

  if p_type not in ('student', 'id') or p_type is null then
    raise exception 'Unknown badge.' using errcode = '22023';
  end if;
  chosen := coalesce(
    p_method,
    case p_type when 'student' then 'studentCard' else 'idPhoto' end
  );
  if not (
    (p_type = 'student' and chosen in ('universityEmail', 'studentCard'))
    or (p_type = 'id' and chosen = 'idPhoto')
  ) then
    raise exception 'This method does not apply to this badge.'
      using errcode = '22023';
  end if;
  if chosen = 'universityEmail'
     and coalesce(trim(p_university_email), '') !~ '^[^@\s]+@[^@\s]+\.[^@\s]+$' then
    raise exception 'A valid university e-mail is required.'
      using errcode = '22023';
  end if;

  status := coalesce(me.verifications ->> p_type, 'notVerified');
  if status = 'verified' then
    raise exception 'Badge already verified.';
  end if;
  if status = 'inReview' then
    raise exception 'This badge is already in review.';
  end if;

  -- A rejected badge can be submitted again: the old reason is dropped.
  update public.users
  set verifications = verifications || jsonb_build_object(p_type, 'inReview'),
      rejections = rejections - p_type
  where id = me.id
  returning * into me;
  return me;
end;
$$;

-- ---------------------------------------------------------------------------
-- 5. Delete account (AuthRepository.deleteAccount)
-- ---------------------------------------------------------------------------

-- Same effects as InMemoryAuthRepository.deleteAccount:
--   * open tasks the person owns, and open direct requests sent to them,
--     become 'cancelled' (assigned / completed tasks stay as they are);
--   * their pending applications are removed;
--   * their notifications and blocks (both directions) are removed;
--   * the profile is anonymised (phone, name, city, bio, photo, telegram,
--     skills, tags, portfolio and badges erased, is_deleted = true).
-- Also removes their push tokens, and their Supabase Auth user: the phone is
-- erased there too, and signing in again with the same number creates a new
-- account, like the in-memory backend.
create or replace function public.delete_my_account()
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  me text := public.current_user_id();
  deleted boolean;
begin
  if me is null then
    raise exception 'Not signed in.' using errcode = '42501';
  end if;
  select is_deleted into deleted from public.users where id = me for update;
  if not found then
    raise exception 'User not found.' using errcode = 'P0002';
  end if;
  if deleted then
    raise exception 'Account already deleted.';
  end if;

  update public.tasks
  set status = 'cancelled'
  where status = 'open' and (owner_id = me or direct_request_to_id = me);

  delete from public.applications
  where applicant_id = me and status = 'pending';

  delete from public.notifications where user_id = me;
  delete from public.blocks where blocker_id = me or blocked_id = me;
  delete from public.device_tokens where user_id = me;

  update public.users
  set phone = '', name = '', city = '', bio = '',
      avatar_asset = null, telegram = null,
      skills = '[]', custom_tags = '[]', portfolio = '[]',
      verifications = '{}', rejections = '{}',
      is_deleted = true
  where id = me;

  delete from auth.users where id = auth.uid();
end;
$$;

-- ---------------------------------------------------------------------------
-- Grants: signed-in users only
-- ---------------------------------------------------------------------------

revoke execute on function public.review_is_revealed(text, text, bigint) from public, anon;
grant execute on function public.review_is_revealed(text, text, bigint) to authenticated;
revoke execute on function public.user_stats(text[]) from public, anon;
grant execute on function public.user_stats(text[]) to authenticated;
revoke execute on function public.submit_verification(text, text, text) from public, anon;
grant execute on function public.submit_verification(text, text, text) to authenticated;
revoke execute on function public.delete_my_account() from public, anon;
grant execute on function public.delete_my_account() to authenticated;

-- init.sql grants application_count BEFORE creating it, so running it top
-- to bottom stops there (or leaves the function open to anon). Repeat the
-- grant now that the function exists.
revoke execute on function public.application_count(text) from public, anon;
grant execute on function public.application_count(text) to authenticated;
