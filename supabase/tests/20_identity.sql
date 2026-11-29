begin;

insert into auth.users (id) values ('00000000-0000-0000-0000-000000000011');

select tests.assert_eq(
  (select count(*) from public.citizen_profiles
   where user_id = '00000000-0000-0000-0000-000000000011'),
  1::bigint,
  'auth hook creates a citizen profile'
);

insert into public.lgus (slug, name) values ('cabadbaran', 'Cabadbaran City');

insert into public.citizen_profiles (user_id, home_lgu_id, display_name, phone)
values (
  '00000000-0000-0000-0000-000000000011',
  (select id from public.lgus where slug = 'cabadbaran'),
  'Ka-barangay',
  '+63 917 555 0142'
)
on conflict (user_id) do update
set home_lgu_id = excluded.home_lgu_id,
    display_name = excluded.display_name,
    phone = excluded.phone;

select tests.assert_eq(
  (select count(*) from public.citizen_profiles),
  1::bigint,
  'one citizen profile inserted'
);

do $$
begin
  begin
    insert into public.citizen_verifications (user_id, lgu_id, id_type, status, reviewed_at)
    values (
      '00000000-0000-0000-0000-000000000011',
      (select id from public.lgus where slug = 'cabadbaran'),
      'philsys',
      'approved',
      now()
    );
    raise exception 'ASSERT FAILED: approved verification without expiry accepted';
  exception when check_violation then null;
  end;
end $$;

insert into public.citizen_verifications (
  user_id, lgu_id, id_type, status, reviewed_at, expires_at
) values (
  '00000000-0000-0000-0000-000000000011',
  (select id from public.lgus where slug = 'cabadbaran'),
  'philsys',
  'approved',
  now(),
  now() + interval '24 months'
);

select tests.assert_eq(
  (select count(*) from public.citizen_verifications where status = 'approved'),
  1::bigint,
  'approved verification inserted'
);

do $$
begin
  begin
    insert into public.citizen_verifications (user_id, lgu_id, id_type, status)
    values (
      '00000000-0000-0000-0000-000000000011',
      (select id from public.lgus where slug = 'cabadbaran'),
      'passport',
      'pending'
    );
    raise exception 'ASSERT FAILED: second active verification accepted';
  exception when unique_violation then null;
  end;
end $$;

insert into public.medical_profiles (user_id, blood_type, allergies, conditions)
values (
  '00000000-0000-0000-0000-000000000011',
  'O+',
  array['Penicillin', 'shellfish'],
  array['Asthma']
);

insert into public.emergency_contacts (user_id, name, phone, relationship, is_primary)
values (
  '00000000-0000-0000-0000-000000000011',
  'Ana Cruz',
  '+63 917 555 0204',
  'Sister',
  true
);

do $$
begin
  begin
    insert into public.emergency_contacts (user_id, name, phone, relationship, is_primary)
    values (
      '00000000-0000-0000-0000-000000000011',
      'Second Contact',
      '+63 917 555 9999',
      'Friend',
      true
    );
    raise exception 'ASSERT FAILED: second primary emergency contact accepted';
  exception when unique_violation then null;
  end;
end $$;

do $$
begin
  begin
    insert into public.emergency_contacts (user_id, name, phone)
    values ('00000000-0000-0000-0000-000000000011', 'No Phone', '   ');
    raise exception 'ASSERT FAILED: blank phone contact accepted';
  exception when check_violation then null;
  end;
end $$;

insert into public.household_members (user_id, name, relationship, birth_date, is_dependent)
values (
  '00000000-0000-0000-0000-000000000011',
  'Lola Maria',
  'Grandmother',
  '1950-05-01',
  true
);

select tests.assert_eq(
  (select count(*) from public.household_members),
  1::bigint,
  'one household member inserted'
);

rollback;
