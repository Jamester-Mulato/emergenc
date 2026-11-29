-- Auth hook: every new auth user gets a citizen profile.
create or replace function private.on_auth_user_created()
returns trigger
language plpgsql security definer
set search_path = ''
as $$
begin
  insert into public.citizen_profiles (user_id, phone)
  values (new.id, new.phone)
  on conflict (user_id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function private.on_auth_user_created();
