begin;

insert into public.lgus (slug, name, region, province)
values ('cabadbaran', 'Cabadbaran City', 'Caraga', 'Agusan del Norte')
on conflict (slug) do update
set name = excluded.name, region = excluded.region, province = excluded.province;

insert into public.barangays (lgu_id, code, name, boundary_geojson)
values
  ((select id from public.lgus where slug = 'cabadbaran'), 'POB-01', 'Poblacion 1',
   '{"type":"Polygon","coordinates":[[[125.515,9.105],[125.535,9.105],[125.535,9.130],[125.515,9.130],[125.515,9.105]]]}'::jsonb),
  ((select id from public.lgus where slug = 'cabadbaran'), 'POB-02', 'Poblacion 2',
   '{"type":"Polygon","coordinates":[[[125.530,9.105],[125.548,9.105],[125.548,9.132],[125.530,9.132],[125.530,9.105]]]}'::jsonb),
  ((select id from public.lgus where slug = 'cabadbaran'), 'POB-03', 'Poblacion 3',
   '{"type":"Polygon","coordinates":[[[125.525,9.115],[125.548,9.115],[125.548,9.142],[125.525,9.142],[125.525,9.115]]]}'::jsonb)
on conflict (lgu_id, code) do update
set name = excluded.name, boundary_geojson = excluded.boundary_geojson;

insert into public.offices (lgu_id, org_type, kind, name, contact)
values
  ((select id from public.lgus where slug = 'cabadbaran'), 'lgu', 'command_center',
   'Cabadbaran Command Center', '{"phone":"+63 85 343 1000"}'::jsonb),
  ((select id from public.lgus where slug = 'cabadbaran'), 'lgu', 'cho_ems',
   'Cabadbaran City Health Office', '{"phone":"+63 85 343 1122"}'::jsonb),
  ((select id from public.lgus where slug = 'cabadbaran'), 'lgu', 'bfp',
   'BFP Cabadbaran Fire Station', '{"phone":"+63 85 343 1111"}'::jsonb),
  ((select id from public.lgus where slug = 'cabadbaran'), 'lgu', 'cswdo',
   'Cabadbaran CSWDO', '{"phone":"+63 85 343 1133"}'::jsonb),
  ((select id from public.lgus where slug = 'cabadbaran'), 'national_agency', 'pnp',
   'Cabadbaran Police Station', '{"phone":"+63 85 343 1144"}'::jsonb)
on conflict (lgu_id, kind, name) do update
set contact = excluded.contact, org_type = excluded.org_type;

insert into public.office_services (office_id, service_type)
values
  ((select id from public.offices where name = 'Cabadbaran Command Center'), 'medical_transport'),
  ((select id from public.offices where name = 'Cabadbaran Command Center'), 'fire_suppression'),
  ((select id from public.offices where name = 'Cabadbaran Command Center'), 'rescue'),
  ((select id from public.offices where name = 'Cabadbaran Command Center'), 'police'),
  ((select id from public.offices where name = 'Cabadbaran Command Center'), 'welfare'),
  ((select id from public.offices where name = 'Cabadbaran City Health Office'), 'medical_transport'),
  ((select id from public.offices where name = 'BFP Cabadbaran Fire Station'), 'fire_suppression'),
  ((select id from public.offices where name = 'BFP Cabadbaran Fire Station'), 'rescue'),
  ((select id from public.offices where name = 'Cabadbaran CSWDO'), 'welfare'),
  ((select id from public.offices where name = 'Cabadbaran Police Station'), 'police')
on conflict do nothing;

insert into public.service_catalog (code, label, category, citizen_visible, sort_order)
values
  ('emergency', 'Emergency room', 'care', true, 10),
  ('hospital_care', 'Hospital care', 'care', true, 20),
  ('primary_care', 'Primary care', 'care', true, 30),
  ('maternal_care', 'Maternal care', 'care', true, 40),
  ('maternity', 'Maternity', 'care', true, 50),
  ('immunization', 'Immunization', 'prevention', true, 60),
  ('laboratory', 'Laboratory', 'diagnostics', true, 70),
  ('xray', 'X-ray', 'diagnostics', true, 80),
  ('ultrasound', 'Ultrasound', 'diagnostics', true, 90),
  ('pharmacy', 'Pharmacy', 'medicine', true, 100),
  ('consultation', 'Consultation', 'care', true, 110),
  ('general_medicine', 'General medicine', 'care', true, 120),
  ('referral', 'Referral', 'coordination', true, 130)
on conflict (code) do update
set label = excluded.label, category = excluded.category,
    citizen_visible = excluded.citizen_visible, sort_order = excluded.sort_order;

insert into public.facilities (
  lgu_id, slug, name, kind, ownership, facility_level, barangay_id,
  address_line, latitude, longitude, phone, emergency_phone, open_24,
  office_id, verification_status, last_verified_at, next_review_at,
  public_listing, provenance, status, published_at
) values
  ((select id from public.lgus where slug = 'cabadbaran'), 'cabadbaran-district',
   'Cabadbaran District Hospital', 'hospital', 'public', 'level_2',
   (select id from public.barangays where code = 'POB-01'),
   'A. Dagani Street, Poblacion 11, Cabadbaran', 9.1142, 125.5278,
   '+63 85 343 1000', '+63 85 343 1000', true,
   (select id from public.offices where name = 'Cabadbaran City Health Office'),
   'lgu_verified_with_live_status', now() - interval '10 days', now() + interval '170 days',
   true, 'field_survey', 'published', now() - interval '10 days'),
  ((select id from public.lgus where slug = 'cabadbaran'), 'duay-hospital',
   'Duay Hospital', 'hospital', 'private', 'level_1',
   (select id from public.barangays where code = 'POB-01'),
   'A. Dagani Street, Poblacion 11, Cabadbaran', 9.1148, 125.5276,
   '+63 85 343 1889', '+63 85 343 1889', true,
   (select id from public.offices where name = 'Cabadbaran City Health Office'),
   'lgu_verified_with_live_status', now() - interval '10 days', now() + interval '170 days',
   true, 'field_survey', 'published', now() - interval '10 days'),
  ((select id from public.lgus where slug = 'cabadbaran'), 'city-health-office',
   'Cabadbaran City Health Office', 'clinic', 'public', null,
   (select id from public.barangays where code = 'POB-01'),
   'S. Curato Street, Poblacion 11, Cabadbaran', 9.1195, 125.5348,
   '+63 85 343 1122', null, false,
   (select id from public.offices where name = 'Cabadbaran City Health Office'),
   'lgu_verified', now() - interval '10 days', now() + interval '170 days',
   true, 'field_survey', 'published', now() - interval '10 days'),
  ((select id from public.lgus where slug = 'cabadbaran'), 'jongko-clinic',
   'Dr. Jongko''s Clinic', 'clinic', 'private', null,
   (select id from public.barangays where code = 'POB-02'),
   'S. Jongko Street, Poblacion 7, Cabadbaran', 9.1245, 125.5333,
   '+63 85 343 1450', null, false,
   (select id from public.offices where name = 'Cabadbaran City Health Office'),
   'lgu_verified', now() - interval '10 days', now() + interval '170 days',
   true, 'field_survey', 'published', now() - interval '10 days'),
  ((select id from public.lgus where slug = 'cabadbaran'), 'rodriguez-clinic',
   'Dr. Rodriguez Clinic', 'clinic', 'private', null,
   (select id from public.barangays where code = 'POB-03'),
   'Poblacion 9, Cabadbaran', 9.1211, 125.5399,
   '+63 85 343 1771', null, false,
   (select id from public.offices where name = 'Cabadbaran City Health Office'),
   'lgu_verified', now() - interval '10 days', now() + interval '170 days',
   true, 'field_survey', 'published', now() - interval '10 days'),
  ((select id from public.lgus where slug = 'cabadbaran'), 'mercury-poblacion',
   'Mercury Drug · Poblacion', 'pharmacy', 'private', null,
   (select id from public.barangays where code = 'POB-02'),
   'Poblacion 2, Cabadbaran', 9.1232, 125.5352,
   '+63 85 343 2001', null, false,
   (select id from public.offices where name = 'Cabadbaran City Health Office'),
   'lgu_verified', now() - interval '10 days', now() + interval '170 days',
   true, 'field_survey', 'published', now() - interval '10 days'),
  ((select id from public.lgus where slug = 'cabadbaran'), 'generika-sanghan',
   'Generika Drugstore · Sanghan', 'pharmacy', 'private', null,
   (select id from public.barangays where code = 'POB-03'),
   'Sanghan, Cabadbaran', 9.1318, 125.5292,
   '+63 85 343 2044', null, false,
   (select id from public.offices where name = 'Cabadbaran City Health Office'),
   'lgu_verified', now() - interval '10 days', now() + interval '170 days',
   true, 'field_survey', 'published', now() - interval '10 days'),
  ((select id from public.lgus where slug = 'cabadbaran'), 'cabadbaran-diagnostic',
   'Cabadbaran Diagnostic Center', 'laboratory', 'private', null,
   (select id from public.barangays where code = 'POB-03'),
   'Poblacion 3, Cabadbaran', 9.1202, 125.5381,
   '+63 85 343 2210', null, false,
   (select id from public.offices where name = 'Cabadbaran City Health Office'),
   'lgu_verified', now() - interval '10 days', now() + interval '170 days',
   true, 'field_survey', 'published', now() - interval '10 days')
on conflict (lgu_id, slug) do update
set name = excluded.name, kind = excluded.kind, ownership = excluded.ownership,
    facility_level = excluded.facility_level, barangay_id = excluded.barangay_id,
    address_line = excluded.address_line, latitude = excluded.latitude,
    longitude = excluded.longitude, phone = excluded.phone,
    emergency_phone = excluded.emergency_phone, open_24 = excluded.open_24,
    office_id = excluded.office_id, verification_status = excluded.verification_status,
    last_verified_at = excluded.last_verified_at, next_review_at = excluded.next_review_at,
    public_listing = excluded.public_listing, provenance = excluded.provenance,
    status = excluded.status, published_at = excluded.published_at;

insert into public.facility_services (facility_id, service_code, state)
select f.id, v.code, v.state
from public.facilities f
join (values
  ('cabadbaran-district', 'emergency', 'available'),
  ('cabadbaran-district', 'hospital_care', 'available'),
  ('cabadbaran-district', 'laboratory', 'available'),
  ('cabadbaran-district', 'xray', 'available'),
  ('cabadbaran-district', 'maternity', 'available'),
  ('duay-hospital', 'emergency', 'available'),
  ('duay-hospital', 'hospital_care', 'available'),
  ('duay-hospital', 'pharmacy', 'available'),
  ('duay-hospital', 'maternity', 'available'),
  ('city-health-office', 'primary_care', 'available'),
  ('city-health-office', 'maternal_care', 'available'),
  ('city-health-office', 'immunization', 'available'),
  ('city-health-office', 'laboratory', 'available'),
  ('city-health-office', 'referral', 'available'),
  ('jongko-clinic', 'consultation', 'available'),
  ('jongko-clinic', 'primary_care', 'available'),
  ('rodriguez-clinic', 'consultation', 'available'),
  ('rodriguez-clinic', 'general_medicine', 'available'),
  ('mercury-poblacion', 'pharmacy', 'available'),
  ('generika-sanghan', 'pharmacy', 'available'),
  ('cabadbaran-diagnostic', 'laboratory', 'available'),
  ('cabadbaran-diagnostic', 'xray', 'available'),
  ('cabadbaran-diagnostic', 'ultrasound', 'limited')
) as v(slug, code, state) on f.slug = v.slug
where f.lgu_id = (select id from public.lgus where slug = 'cabadbaran')
on conflict (facility_id, service_code) do update
set state = excluded.state, state_source = 'seed';

insert into public.facility_status (
  facility_id, er_status, er_reported_at, er_expires_at, er_source,
  ambulance_status, ambulance_reported_at, ambulance_expires_at, note
) values
  ((select id from public.facilities where slug = 'cabadbaran-district'),
   'open', now() - interval '5 minutes', now() + interval '40 minutes',
   'facility_operator', 'available', now() - interval '3 minutes',
   now() + interval '12 minutes', 'ER accepting patients'),
  ((select id from public.facilities where slug = 'duay-hospital'),
   'divert', now() - interval '8 minutes', now() + interval '37 minutes',
   'facility_operator', 'unavailable', now() - interval '8 minutes',
   now() + interval '7 minutes', 'Temporarily on divert'),
  ((select id from public.facilities where slug = 'city-health-office'),
   'open', now() - interval '2 hours', now() - interval '1 hour',
   'facility_operator', 'unknown', null, null, 'Status needs confirmation')
on conflict (facility_id) do update
set er_status = excluded.er_status, er_reported_at = excluded.er_reported_at,
    er_expires_at = excluded.er_expires_at, er_source = excluded.er_source,
    ambulance_status = excluded.ambulance_status,
    ambulance_reported_at = excluded.ambulance_reported_at,
    ambulance_expires_at = excluded.ambulance_expires_at,
    note = excluded.note;

delete from public.facility_contacts
where facility_id in (
  select id from public.facilities
  where lgu_id = (select id from public.lgus where slug = 'cabadbaran')
);

insert into public.facility_contacts (facility_id, kind, label, phone, is_emergency)
select f.id, v.kind, v.label, v.phone, v.is_emergency
from public.facilities f
join (values
  ('cabadbaran-district', 'er', 'Emergency room', '+63 85 343 1000', true),
  ('cabadbaran-district', 'main', 'Main line', '+63 85 343 1000', false),
  ('duay-hospital', 'er', 'Emergency room', '+63 85 343 1889', true),
  ('city-health-office', 'main', 'Main line', '+63 85 343 1122', false),
  ('jongko-clinic', 'main', 'Main line', '+63 85 343 1450', false),
  ('rodriguez-clinic', 'main', 'Main line', '+63 85 343 1771', false),
  ('mercury-poblacion', 'main', 'Main line', '+63 85 343 2001', false),
  ('generika-sanghan', 'main', 'Main line', '+63 85 343 2044', false),
  ('cabadbaran-diagnostic', 'main', 'Main line', '+63 85 343 2210', false)
) as v(slug, kind, label, phone, is_emergency) on f.slug = v.slug
where f.lgu_id = (select id from public.lgus where slug = 'cabadbaran')
on conflict (facility_id, kind, phone) do update
set label = excluded.label, is_emergency = excluded.is_emergency;

delete from public.facility_accreditations
where facility_id in (
  select id from public.facilities
  where lgu_id = (select id from public.lgus where slug = 'cabadbaran')
);

insert into public.facility_accreditations (
  facility_id, type, number, issuer, valid_from, valid_to, status
)
select f.id, v.type, v.number, v.issuer, v.valid_from, v.valid_to, 'active'
from public.facilities f
join (values
  ('cabadbaran-district', 'doh_license', 'DOH-CAR-001', 'DOH', now() - interval '1 year', now() + interval '2 years'),
  ('cabadbaran-district', 'philhealth', 'PH-001', 'PhilHealth', now() - interval '1 year', now() + interval '2 years'),
  ('duay-hospital', 'philhealth', 'PH-002', 'PhilHealth', now() - interval '1 year', now() + interval '2 years'),
  ('city-health-office', 'doh_license', 'DOH-CAR-002', 'DOH', now() - interval '1 year', now() + interval '2 years')
) as v(slug, type, number, issuer, valid_from, valid_to) on f.slug = v.slug
where f.lgu_id = (select id from public.lgus where slug = 'cabadbaran');

delete from public.facility_public_info
where facility_id in (
  select id from public.facilities
  where lgu_id = (select id from public.lgus where slug = 'cabadbaran')
);

insert into public.facility_public_info (facility_id, section, label, body, position)
select f.id, v.section, v.label, v.body, v.position
from public.facilities f
join (values
  ('cabadbaran-district', 'visit', 'Visiting hours', '8:00 AM to 8:00 PM', 0),
  ('cabadbaran-district', 'entrance', 'ER entrance', 'Use the A. Dagani Street entrance.', 1),
  ('city-health-office', 'requirements', 'What to bring', 'Bring a valid ID and your barangay certificate.', 0)
) as v(slug, section, label, body, position) on f.slug = v.slug
where f.lgu_id = (select id from public.lgus where slug = 'cabadbaran');

delete from public.facility_hours
where facility_id in (
  select id from public.facilities
  where lgu_id = (select id from public.lgus where slug = 'cabadbaran')
);

insert into public.facility_hours (facility_id, day_of_week, opens_at, closes_at, is_24h)
select f.id, d, '08:00'::time, '17:00'::time, false
from public.facilities f
cross join generate_series(1, 5) as d
where f.slug = 'city-health-office'
  and f.lgu_id = (select id from public.lgus where slug = 'cabadbaran');

insert into public.facility_hours (facility_id, day_of_week, opens_at, closes_at, is_24h)
select f.id, d, '09:00'::time, '18:00'::time, false
from public.facilities f
cross join generate_series(1, 6) as d
where f.slug in ('jongko-clinic', 'rodriguez-clinic')
  and f.lgu_id = (select id from public.lgus where slug = 'cabadbaran');

insert into public.facility_hours (facility_id, day_of_week, opens_at, closes_at, is_24h)
select f.id, d, '08:00'::time, '21:00'::time, false
from public.facilities f
cross join generate_series(0, 6) as d
where f.slug = 'mercury-poblacion'
  and f.lgu_id = (select id from public.lgus where slug = 'cabadbaran');

insert into public.facility_hours (facility_id, day_of_week, opens_at, closes_at, is_24h)
select f.id, d, '08:00'::time, '20:00'::time, false
from public.facilities f
cross join generate_series(0, 6) as d
where f.slug = 'generika-sanghan'
  and f.lgu_id = (select id from public.lgus where slug = 'cabadbaran');

insert into public.facility_hours (facility_id, day_of_week, opens_at, closes_at, is_24h)
select f.id, d, '07:00'::time, '17:00'::time, false
from public.facilities f
cross join generate_series(1, 6) as d
where f.slug = 'cabadbaran-diagnostic'
  and f.lgu_id = (select id from public.lgus where slug = 'cabadbaran');

insert into public.advisories (
  lgu_id, slug, title, body, level, category, starts_at, ends_at, status, published_at
) values (
  (select id from public.lgus where slug = 'cabadbaran'),
  'flood-watch',
  'Flood watch along the Cabadbaran River',
  'River levels are rising. Avoid the riverbank and low-lying areas. Follow barangay advisories.',
  'watch',
  'flood',
  now() - interval '1 hour',
  now() + interval '6 hours',
  'active',
  now() - interval '1 hour'
)
on conflict (lgu_id, slug) do update
set title = excluded.title, body = excluded.body, level = excluded.level,
    category = excluded.category, starts_at = excluded.starts_at,
    ends_at = excluded.ends_at, status = excluded.status,
    published_at = excluded.published_at;

insert into public.guides (lgu_id, slug, title, category, status, published_at)
values
  ((select id from public.lgus where slug = 'cabadbaran'), 'cpr', 'Hands-only CPR', 'first_aid', 'published', now()),
  ((select id from public.lgus where slug = 'cabadbaran'), 'bleeding', 'Stop severe bleeding', 'first_aid', 'published', now()),
  ((select id from public.lgus where slug = 'cabadbaran'), 'evacuation', 'Evacuate safely', 'disaster', 'published', now())
on conflict (lgu_id, slug) do update
set title = excluded.title, category = excluded.category,
    status = excluded.status, published_at = excluded.published_at;

insert into public.guide_steps (guide_id, position, title, body)
select g.id, v.position, v.title, v.body
from public.guides g
join (values
  ('cpr', 0, 'Check response', 'Tap the shoulders and shout.'),
  ('cpr', 1, 'Call 911', 'Ask someone to call and get an AED.'),
  ('cpr', 2, 'Push hard', 'Push in the center of the chest, 100 to 120 times a minute.'),
  ('bleeding', 0, 'Press firmly', 'Apply steady pressure with a clean cloth.'),
  ('bleeding', 1, 'Keep pressure', 'Do not lift the cloth; add more on top.'),
  ('bleeding', 2, 'Call 911', 'Call for help and keep the person warm.'),
  ('evacuation', 0, 'Stay calm', 'Follow barangay instructions.'),
  ('evacuation', 1, 'Take essentials', 'Bring IDs, medicine, water, and a phone.'),
  ('evacuation', 2, 'Go to the center', 'Use the designated evacuation center.')
) as v(slug, position, title, body) on g.slug = v.slug
where g.lgu_id = (select id from public.lgus where slug = 'cabadbaran')
on conflict (guide_id, position) do update
set title = excluded.title, body = excluded.body;

insert into public.directory_entries (
  lgu_id, office_id, name, category, phone, alt_phone, hours, is_emergency, status
) values
  ((select id from public.lgus where slug = 'cabadbaran'), null,
   'National Emergency Hotline', 'emergency', '911', null, '24/7', true, 'published'),
  ((select id from public.lgus where slug = 'cabadbaran'),
   (select id from public.offices where name = 'Cabadbaran City Health Office'),
   'Cabadbaran City Health Office', 'health', '+63 85 343 1122', null,
   'Mon-Fri 8:00 AM-5:00 PM', false, 'published'),
  ((select id from public.lgus where slug = 'cabadbaran'),
   (select id from public.offices where name = 'Cabadbaran City Health Office'),
   'Cabadbaran EMS', 'ems', '+63 85 343 1122', null, '24/7', true, 'published'),
  ((select id from public.lgus where slug = 'cabadbaran'), null,
   'Mental Health Desk', 'mental_health', '+63 85 343 1199', null,
   'Mon-Fri 8:00 AM-5:00 PM', false, 'published'),
  ((select id from public.lgus where slug = 'cabadbaran'), null,
   'Philippine Red Cross', 'humanitarian', '143', null, '24/7', true, 'published'),
  ((select id from public.lgus where slug = 'cabadbaran'),
   (select id from public.offices where name = 'BFP Cabadbaran Fire Station'),
   'BFP Cabadbaran Fire Station', 'fire', '+63 85 343 1111', null,
   '24/7', true, 'published')
on conflict (lgu_id, name, category) do update
set phone = excluded.phone, alt_phone = excluded.alt_phone,
    hours = excluded.hours, is_emergency = excluded.is_emergency,
    status = excluded.status;

insert into public.units (lgu_id, office_id, call_sign, kind, status, active)
values
  ((select id from public.lgus where slug = 'cabadbaran'),
   (select id from public.offices where name = 'Cabadbaran City Health Office'),
   'AMB-01', 'ambulance', 'available', true),
  ((select id from public.lgus where slug = 'cabadbaran'),
   (select id from public.offices where name = 'Cabadbaran City Health Office'),
   'AMB-02', 'ambulance', 'available', true),
  ((select id from public.lgus where slug = 'cabadbaran'),
   (select id from public.offices where name = 'BFP Cabadbaran Fire Station'),
   'FT-01', 'fire_truck', 'available', true),
  ((select id from public.lgus where slug = 'cabadbaran'),
   (select id from public.offices where name = 'Cabadbaran Police Station'),
   'PAT-01', 'patrol', 'available', true)
on conflict (lgu_id, call_sign) do update
set office_id = excluded.office_id, kind = excluded.kind,
    status = 'available', active = true;

with lgu as (
  select id from public.lgus where slug = 'cabadbaran'
)
insert into public.sla_policies (
  lgu_id, office_id, service_type, severity,
  ack_seconds, dispatch_seconds, resolve_seconds
)
select lgu.id, null, v.service_type, v.severity, v.ack, v.dispatch, v.resolve
from lgu
cross join (values
  ('medical_transport', 'critical', 60, 120, 1800),
  ('medical_transport', 'major', 120, 300, 3600),
  ('fire_suppression', 'critical', 60, 120, 1800),
  ('police', 'major', 120, 300, 3600),
  ('welfare', 'major', 300, 600, 7200)
) as v(service_type, severity, ack, dispatch, resolve)
where not exists (
  select 1 from public.sla_policies s
  where s.lgu_id = lgu.id
    and s.office_id is null
    and s.service_type = v.service_type
    and s.severity = v.severity
);

commit;
