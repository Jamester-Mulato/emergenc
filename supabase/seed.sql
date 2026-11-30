-- Minimal seed. The only records are two LGU accounts and one honestly
-- incomplete facility. No contact number, coordinate, amount, or deadline is
-- invented. Apply after migrations.
insert into auth.users (id, email)
values
  ('99999999-9999-4999-8999-999999999999', 'seed-cho@emergenc.local'),
  ('88888888-8888-4888-8888-888888888888', 'seed-operator@emergenc.local')
on conflict do nothing;

insert into public.profiles (user_id, full_name, email, account_role)
values
  ('99999999-9999-4999-8999-999999999999',
   'City Health Office Administrator', 'seed-cho@emergenc.local', 'lgu_admin')
on conflict do nothing;

insert into public.facilities
  (facility_id, official_name, facility_type, ownership, address,
   verification_status, publication_status, facility_description)
values
  ('77777777-7777-4777-8777-777777777777',
   'Seed Facility — pending verification', 'other', 'unknown',
   'Cabadbaran City (address pending verification)', 'discovered',
   'unpublished',
   'Seed record for local development. Contact number, coordinates, services, '
   'and sources must be added by an officer before verification.')
on conflict do nothing;

insert into public.profiles
  (user_id, full_name, email, account_role, assigned_facility_id)
values
  ('88888888-8888-4888-8888-888888888888',
   'Seed Facility Operator', 'seed-operator@emergenc.local',
   'facility_operator', '77777777-7777-4777-8777-777777777777')
on conflict do nothing;
