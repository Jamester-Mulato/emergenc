-- Assistance is available to every phone-verified account.
-- Government ID verification is optional trust data; it does not gate access.
drop policy if exists assistance_programmes_verified_read on public.assistance_programmes;

create policy assistance_programmes_phone_read on public.assistance_programmes
  for select to authenticated
  using (status = 'published' and private.is_phone_verified());
