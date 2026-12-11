-- Checks for migrations/20261212000000_auth_users.sql, run by
-- run_sql_checks.sh after the stubs, init.sql, seed.sql and the migration.
-- Every check raises (and stops the run) when it fails.
--
-- "Acting as" a user = what PostgREST does for a request with their JWT:
--   set request.jwt.claim.sub = '<uuid>'; set request.jwt.claims = '{...}';
--   set role authenticated;

\set ON_ERROR_STOP 1
\set QUIET 1

-- ---------------------------------------------------------------------------
-- Helpers
-- ---------------------------------------------------------------------------

create schema checks;

-- Runs p_sql and requires it to fail with SQLSTATE p_code.
create function checks.expect_error(p_sql text, p_code text)
returns void language plpgsql as $$
begin
  begin
    execute p_sql;
  exception when others then
    if sqlstate <> p_code then
      raise exception 'FAIL: expected % but got % (%) for: %',
        p_code, sqlstate, sqlerrm, p_sql;
    end if;
    raise notice 'ok   refused (%): %', p_code, p_sql;
    return;
  end;
  raise exception 'FAIL: expected error % but it succeeded: %', p_code, p_sql;
end $$;

create function checks.ok(p_cond boolean, p_what text)
returns void language plpgsql as $$
begin
  if p_cond is distinct from true then
    raise exception 'FAIL: %', p_what;
  end if;
  raise notice 'ok   %', p_what;
end $$;

create function checks.now_ms() returns bigint
language sql stable as $$ select (extract(epoch from now()) * 1000)::bigint $$;

grant usage on schema checks to anon, authenticated;
grant execute on all functions in schema checks to anon, authenticated;

-- ---------------------------------------------------------------------------
-- Fixtures (as postgres, like the dashboard)
-- ---------------------------------------------------------------------------

insert into auth.users (id, phone) values
  ('11111111-1111-1111-1111-111111111111', '213770000001'),  -- U1: signs up
  ('22222222-2222-2222-2222-222222222222', '213770000002'),  -- U2
  ('33333333-3333-3333-3333-333333333333', '213770000003'),  -- U3: stats
  ('44444444-4444-4444-4444-444444444444', '213770000004'),  -- U4: deletes
  ('55555555-5555-5555-5555-555555555555', '213555123456');  -- seed u_me's number

insert into public.users (id, phone, name, city, skills, telegram, verifications) values
  ('22222222-2222-2222-2222-222222222222', '770000002', 'User Two', 'Alger', '["design"]', 'user_two', '{}'),
  ('33333333-3333-3333-3333-333333333333', '770000003', 'User Three', 'Oran', '["writing"]', 'user_three', '{}'),
  ('44444444-4444-4444-4444-444444444444', '770000004', 'User Four', 'Alger', '["tutoring"]', 'user_four',
   '{"student":"verified"}');

-- Stats fixture. U3's expected numbers:
--   provider reviews visible: s_t1 (5, counterpart reviewed) and s_t5 (2,
--   15 days old) -> average 3.5, count 2;
--   client review on s_t2 (1 day old, no counterpart) -> hidden -> 0, 0;
--   completed as provider: s_t1, s_t5 -> 2 (s_t4 is only assigned);
--   completed as client: s_t2 -> 1 (s_t3 has no provider).
-- s_t1 is a direct request U2 -> U3: RLS hides it from U1, but it counts.
insert into public.tasks (id, owner_id, title, description, category, budget, deadline, mode, created_at, status, assigned_provider_id, direct_request_to_id) values
  ('s_t1', '22222222-2222-2222-2222-222222222222', 'S1', 'S1', 'design', 1000, 0, 'remote', 0, 'completed', '33333333-3333-3333-3333-333333333333', '33333333-3333-3333-3333-333333333333'),
  ('s_t2', '33333333-3333-3333-3333-333333333333', 'S2', 'S2', 'design', 1000, 0, 'remote', 0, 'completed', '22222222-2222-2222-2222-222222222222', null),
  ('s_t3', '33333333-3333-3333-3333-333333333333', 'S3', 'S3', 'design', 1000, 0, 'remote', 0, 'completed', null, null),
  ('s_t4', '22222222-2222-2222-2222-222222222222', 'S4', 'S4', 'design', 1000, 0, 'remote', 0, 'assigned', '33333333-3333-3333-3333-333333333333', null),
  ('s_t5', '22222222-2222-2222-2222-222222222222', 'S5', 'S5', 'design', 1000, 0, 'remote', 0, 'completed', '33333333-3333-3333-3333-333333333333', null);

insert into public.reviews (id, task_id, author_id, target_id, target_role, rating, created_at) values
  ('s_r1', 's_t1', '22222222-2222-2222-2222-222222222222', '33333333-3333-3333-3333-333333333333', 'asProvider', 5, checks.now_ms() - 86400000),
  ('s_r2', 's_t1', '33333333-3333-3333-3333-333333333333', '22222222-2222-2222-2222-222222222222', 'asClient', 4, checks.now_ms() - 86400000),
  ('s_r3', 's_t2', '22222222-2222-2222-2222-222222222222', '33333333-3333-3333-3333-333333333333', 'asClient', 1, checks.now_ms() - 86400000),
  ('s_r4', 's_t5', '22222222-2222-2222-2222-222222222222', '33333333-3333-3333-3333-333333333333', 'asProvider', 2, checks.now_ms() - 15 * 86400000::bigint);

-- Delete-account fixture for U4.
insert into public.tasks (id, owner_id, title, description, category, budget, deadline, mode, created_at, status, assigned_provider_id, direct_request_to_id) values
  ('d_open',     '44444444-4444-4444-4444-444444444444', 'D', 'D', 'design', 1, 0, 'remote', 0, 'open', null, null),
  ('d_assigned', '44444444-4444-4444-4444-444444444444', 'D', 'D', 'design', 1, 0, 'remote', 0, 'assigned', '22222222-2222-2222-2222-222222222222', null),
  ('d_done',     '44444444-4444-4444-4444-444444444444', 'D', 'D', 'design', 1, 0, 'remote', 0, 'completed', '22222222-2222-2222-2222-222222222222', null),
  ('d_direct',   '22222222-2222-2222-2222-222222222222', 'D', 'D', 'design', 1, 0, 'remote', 0, 'open', null, '44444444-4444-4444-4444-444444444444'),
  ('d_other',    '22222222-2222-2222-2222-222222222222', 'D', 'D', 'design', 1, 0, 'remote', 0, 'open', null, null),
  ('d_hired',    '22222222-2222-2222-2222-222222222222', 'D', 'D', 'design', 1, 0, 'remote', 0, 'assigned', '44444444-4444-4444-4444-444444444444', null);
insert into public.applications (id, task_id, applicant_id, message, created_at, status) values
  ('d_app_pending', 'd_other', '44444444-4444-4444-4444-444444444444', 'Hi', 0, 'pending'),
  ('d_app_accepted', 'd_hired', '44444444-4444-4444-4444-444444444444', 'Hi', 0, 'accepted');
insert into public.notifications (id, user_id, type, created_at) values
  ('d_n4', '44444444-4444-4444-4444-444444444444', 'newApplication', 0),
  ('d_n2', '22222222-2222-2222-2222-222222222222', 'newApplication', 0);
insert into public.blocks (blocker_id, blocked_id) values
  ('44444444-4444-4444-4444-444444444444', '22222222-2222-2222-2222-222222222222'),
  ('22222222-2222-2222-2222-222222222222', '44444444-4444-4444-4444-444444444444'),
  ('22222222-2222-2222-2222-222222222222', '33333333-3333-3333-3333-333333333333');
insert into public.device_tokens (token, user_id, updated_at) values
  ('d_token4', '44444444-4444-4444-4444-444444444444', 0);

-- ---------------------------------------------------------------------------
-- U1 signs up: no self-granted badges, verified phone only
-- ---------------------------------------------------------------------------

set request.jwt.claim.sub = '11111111-1111-1111-1111-111111111111';
set request.jwt.claims = '{"sub":"11111111-1111-1111-1111-111111111111","phone":"213770000001","role":"authenticated"}';
set role authenticated;

select checks.expect_error($$
  insert into public.users (id, phone, name, city, verifications)
  values ('11111111-1111-1111-1111-111111111111', '770000001', 'U1', 'Alger', '{"student":"verified"}')
$$, '42501');
select checks.expect_error($$
  insert into public.users (id, phone, name, city, is_deleted)
  values ('11111111-1111-1111-1111-111111111111', '770000001', 'U1', 'Alger', true)
$$, '42501');
select checks.expect_error($$
  insert into public.users (id, phone, name, city)
  values ('11111111-1111-1111-1111-111111111111', '661000001', 'U1', 'Alger')
$$, '42501');
select checks.expect_error($$
  insert into public.users (id, phone, name, city)
  values ('22222222-2222-2222-2222-222222222222', '770000001', 'U1', 'Alger')
$$, '42501');

insert into public.users (id, phone, name, city, verifications, rejections)
values ('11111111-1111-1111-1111-111111111111', '770000001', 'U1', 'Alger', '{}', '{}');
select checks.ok((select count(*) from public.users) = 1, 'U1 registered and sees only their own users row');

-- Editable columns stay editable...
update public.users
set name = 'User One', city = 'Oran', bio = 'Hi', avatar_asset = 'a.png',
    telegram = 'user_one', skills = '["design"]', custom_tags = '["Figma"]',
    portfolio = '[{"id":"p1","title":"Logo"}]'
where id = '11111111-1111-1111-1111-111111111111';
select checks.ok(
  (select name = 'User One' and telegram = 'user_one' and skills = '["design"]'
   from public.users where id = '11111111-1111-1111-1111-111111111111'),
  'U1 edits name, city, bio, avatar, telegram, skills, tags, portfolio');

-- ...the protected ones do not.
select checks.expect_error($$update public.users set verifications = '{"student":"verified","id":"verified"}' where id = '11111111-1111-1111-1111-111111111111'$$, '42501');
select checks.expect_error($$update public.users set rejections = '{"id":"other"}' where id = '11111111-1111-1111-1111-111111111111'$$, '42501');
select checks.expect_error($$update public.users set phone = '661000001' where id = '11111111-1111-1111-1111-111111111111'$$, '42501');
select checks.expect_error($$update public.users set is_deleted = true where id = '11111111-1111-1111-1111-111111111111'$$, '42501');
select checks.expect_error($$update public.users set id = 'u_hacker' where id = '11111111-1111-1111-1111-111111111111'$$, '42501');

-- Other people's rows: invisible and untouchable.
update public.users set name = 'Hacked' where id = 'u_me';
reset role;
select checks.ok((select name from public.users where id = 'u_me') = 'Yacine Benali', 'U1 cannot update u_me');
set role authenticated;
select checks.ok((select count(*) from public.users where id = 'u_me') = 0, 'U1 cannot read u_me''s private row');
select checks.ok(
  (select phone = '' and rejections = '{}' from public.public_profiles where id = 'u_me'),
  'public_profiles hides the phone of others');
select checks.ok(
  not exists (select 1 from information_schema.columns
              where table_schema = 'public' and table_name = 'public_profiles'
                and column_name = 'telegram'),
  'public_profiles has no telegram column');
select checks.ok(
  (select count(*) from public.contact_links('d_assigned')) = 0,
  'contact_links gives nothing to someone outside the task');

-- ---------------------------------------------------------------------------
-- submit_verification (same rules as InMemoryUserRepository)
-- ---------------------------------------------------------------------------

select checks.expect_error($$select public.submit_verification('student', 'universityEmail', 'not-an-email')$$, '22023');
select checks.expect_error($$select public.submit_verification('student', 'universityEmail', null)$$, '22023');
select checks.expect_error($$select public.submit_verification('id', 'studentCard')$$, '22023');
select checks.expect_error($$select public.submit_verification('student', 'idPhoto')$$, '22023');
select checks.expect_error($$select public.submit_verification('driver')$$, '22023');

select checks.ok(
  (select (public.submit_verification('student', 'universityEmail', ' u1@ensia.edu.dz ')).verifications
     = '{"student":"inReview"}'),
  'student badge by university e-mail goes to inReview');
select checks.expect_error($$select public.submit_verification('student')$$, 'P0001');
select checks.ok(
  (select (public.submit_verification('id')).verifications
     = '{"student":"inReview","id":"inReview"}'),
  'id badge (default idPhoto) goes to inReview');

-- The team rejects the student badge in the dashboard; U1 tries again.
reset role;
update public.users
set verifications = verifications || '{"student":"rejected"}',
    rejections = '{"student":"unreadablePhoto"}'
where id = '11111111-1111-1111-1111-111111111111';
set role authenticated;
select checks.ok(
  (select v.verifications ->> 'student' = 'inReview' and v.rejections = '{}'
   from public.submit_verification('student', 'studentCard') v),
  'a rejected badge can be submitted again and loses its old reason');

-- The team approves; a verified badge cannot be submitted again.
reset role;
update public.users set verifications = verifications || '{"id":"verified"}'
where id = '11111111-1111-1111-1111-111111111111';
set role authenticated;
select checks.expect_error($$select public.submit_verification('id')$$, 'P0001');

-- ---------------------------------------------------------------------------
-- user_stats (same numbers as InMemoryDatabase.statsOf)
-- ---------------------------------------------------------------------------

select checks.ok((select count(*) from public.tasks where id = 's_t1') = 0,
  'U1 cannot see the direct request s_t1');
select checks.ok(
  (select row(provider_average, provider_count, client_average, client_count,
              tasks_completed_as_provider, tasks_completed_as_client)
          = row(3.5::float8, 2, 0::float8, 0, 2, 1)
   from public.user_stats(array['33333333-3333-3333-3333-333333333333']) ),
  'U3: reveal rule (counterpart / 14 days), hidden direct request counted');
select checks.ok(
  (select row(provider_average, provider_count, client_average, client_count,
              tasks_completed_as_provider, tasks_completed_as_client)
          = row(0::float8, 0, 4::float8, 1, 2, 2)
   from public.user_stats(array['22222222-2222-2222-2222-222222222222'])),
  'U2: client rating revealed by the counterpart review (s_t2, d_done / s_t1, s_t5)');
select checks.ok(
  (select count(*) from public.user_stats(array[
     '22222222-2222-2222-2222-222222222222', '33333333-3333-3333-3333-333333333333',
     'nobody'])) = 2,
  'user_stats returns one row per existing id (the app throws notFound for the rest)');
select checks.ok(
  (select tasks_completed_as_provider >= 1 from public.user_stats(array['u_amina'])),
  'user_stats works on the seed data');

-- ---------------------------------------------------------------------------
-- One account per number
-- ---------------------------------------------------------------------------

reset role;
set request.jwt.claim.sub = '55555555-5555-5555-5555-555555555555';
set request.jwt.claims = '{"sub":"55555555-5555-5555-5555-555555555555","phone":"213555123456"}';
set role authenticated;
select checks.expect_error($$
  insert into public.users (id, phone, name, city)
  values ('55555555-5555-5555-5555-555555555555', '555123456', 'Copy', 'Alger')
$$, '23505');

-- ---------------------------------------------------------------------------
-- delete_my_account (same effects as InMemoryAuthRepository.deleteAccount)
-- ---------------------------------------------------------------------------

reset role;
set request.jwt.claim.sub = '44444444-4444-4444-4444-444444444444';
set request.jwt.claims = '{"sub":"44444444-4444-4444-4444-444444444444","phone":"213770000004"}';
set role authenticated;
select public.delete_my_account();
select checks.expect_error($$select public.delete_my_account()$$, 'P0001');
select checks.expect_error($$update public.users set name = 'Back' where id = '44444444-4444-4444-4444-444444444444'$$, '42501');

reset role;
select checks.ok(
  (select phone = '' and name = '' and city = '' and bio = '' and avatar_asset is null
          and telegram is null and skills = '[]' and custom_tags = '[]'
          and portfolio = '[]' and verifications = '{}' and rejections = '{}'
          and is_deleted
   from public.users where id = '44444444-4444-4444-4444-444444444444'),
  'profile anonymised and marked deleted');
select checks.ok((select status from public.tasks where id = 'd_open') = 'cancelled', 'own open task cancelled');
select checks.ok((select status from public.tasks where id = 'd_direct') = 'cancelled', 'open direct request to them cancelled');
select checks.ok((select status from public.tasks where id = 'd_assigned') = 'assigned', 'assigned task stays');
select checks.ok((select status from public.tasks where id = 'd_done') = 'completed', 'completed task stays');
select checks.ok((select status from public.tasks where id = 'd_other') = 'open', 'other people''s open task stays');
select checks.ok(not exists (select 1 from public.applications where id = 'd_app_pending'), 'pending application removed');
select checks.ok(exists (select 1 from public.applications where id = 'd_app_accepted'), 'accepted application stays');
select checks.ok(not exists (select 1 from public.notifications where id = 'd_n4'), 'their notifications removed');
select checks.ok(exists (select 1 from public.notifications where id = 'd_n2'), 'other people''s notifications stay');
select checks.ok(
  not exists (select 1 from public.blocks
              where '44444444-4444-4444-4444-444444444444' in (blocker_id, blocked_id)),
  'their blocks removed in both directions');
select checks.ok((select count(*) from public.blocks) = 1, 'other blocks stay');
select checks.ok(not exists (select 1 from public.device_tokens where user_id = '44444444-4444-4444-4444-444444444444'), 'push tokens removed');
select checks.ok(not exists (select 1 from auth.users where id = '44444444-4444-4444-4444-444444444444'), 'auth user removed (phone erased)');

-- ---------------------------------------------------------------------------
-- Signed-out callers (anon) cannot call anything
-- ---------------------------------------------------------------------------

set request.jwt.claim.sub = '';
set request.jwt.claims = '';
set role anon;
select checks.expect_error($$select * from public.user_stats(array['u_me'])$$, '42501');
select checks.expect_error($$select public.submit_verification('id')$$, '42501');
select checks.expect_error($$select public.delete_my_account()$$, '42501');
select checks.expect_error($$select public.review_is_revealed('t', 'u', 0)$$, '42501');
select checks.expect_error($$select public.application_count('t_poster')$$, '42501');
select checks.ok((select count(*) from public.users) = 0, 'anon reads no users');
reset role;

\echo 'All auth/users SQL checks passed.'
