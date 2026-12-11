-- Tasky: application counts for a page of tasks.
--
-- `application_count(text)` (init.sql) handles one task. H1 and H2 ask for a
-- page of tasks at once, and row-level security hides other people's
-- applications, so a normal select would return 0 for tasks the caller does
-- not own. This security-definer function returns the real count for every
-- task the caller is allowed to see, and 0 for tasks with no application.

create or replace function public.application_counts(p_task_ids text[])
returns table (task_id text, count integer)
language sql
stable
security definer
set search_path = public
as $$
  select t.id as task_id, count(a.id)::integer as count
  from public.tasks t
  left join public.applications a on a.task_id = t.id
  where t.id = any(p_task_ids)
    and (
      t.direct_request_to_id is null
      or public.current_user_id() in (
        t.owner_id, t.direct_request_to_id, t.assigned_provider_id
      )
    )
  group by t.id;
$$;

revoke execute on function public.application_counts(text[]) from public, anon;
grant execute on function public.application_counts(text[]) to authenticated;
