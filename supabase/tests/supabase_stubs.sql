-- Minimal stand-ins for what a Supabase project already has, so the
-- migrations can run on a plain postgres:16 container (run_sql_checks.sh).
-- NOT for a real Supabase project.

create role anon nologin;
create role authenticated nologin;
create role service_role nologin bypassrls;
create role supabase_auth_admin nologin;

create schema auth;

-- Supabase Auth's users (only the columns the migrations use).
create table auth.users (
  id    uuid primary key,
  phone text
);

-- Same sources as Supabase: the JWT given to PostgREST.
create function auth.uid() returns uuid
language sql stable
as $$ select nullif(current_setting('request.jwt.claim.sub', true), '')::uuid $$;

create function auth.jwt() returns jsonb
language sql stable
as $$
  select coalesce(nullif(current_setting('request.jwt.claims', true), ''), '{}')::jsonb
$$;

grant usage on schema auth to anon, authenticated;
grant execute on all functions in schema auth to anon, authenticated;

-- Supabase gives the API roles table privileges by default; row-level
-- security then decides which rows they see.
grant usage on schema public to anon, authenticated, service_role;
alter default privileges in schema public
  grant all on tables to anon, authenticated, service_role;
alter default privileges in schema public
  grant all on sequences to anon, authenticated, service_role;
