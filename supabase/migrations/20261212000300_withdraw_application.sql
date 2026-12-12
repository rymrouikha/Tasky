-- An applicant can take back their own application until it is handled.
create policy applications_delete_own_pending on public.applications
  for delete to authenticated using (
    applicant_id = public.current_user_id() and status = 'pending'
  );