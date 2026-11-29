-- Row-level security and explicit grants.
-- Every table is protected; policies call private security-definer helpers.

alter table public.lgus enable row level security;
alter table public.lgus force row level security;
alter table public.barangays enable row level security;
alter table public.barangays force row level security;
alter table public.offices enable row level security;
alter table public.offices force row level security;
alter table public.office_services enable row level security;
alter table public.office_services force row level security;
alter table public.staff_memberships enable row level security;
alter table public.staff_memberships force row level security;

alter table public.citizen_profiles enable row level security;
alter table public.citizen_profiles force row level security;
alter table public.citizen_verifications enable row level security;
alter table public.citizen_verifications force row level security;
alter table public.medical_profiles enable row level security;
alter table public.medical_profiles force row level security;
alter table public.emergency_contacts enable row level security;
alter table public.emergency_contacts force row level security;
alter table public.household_members enable row level security;
alter table public.household_members force row level security;

alter table public.service_catalog enable row level security;
alter table public.service_catalog force row level security;
alter table public.facilities enable row level security;
alter table public.facilities force row level security;
alter table public.facility_services enable row level security;
alter table public.facility_services force row level security;
alter table public.facility_status enable row level security;
alter table public.facility_status force row level security;
alter table public.facility_status_events enable row level security;
alter table public.facility_status_events force row level security;
alter table public.facility_verifications enable row level security;
alter table public.facility_verifications force row level security;
alter table public.facility_operators enable row level security;
alter table public.facility_operators force row level security;
alter table public.facility_hours enable row level security;
alter table public.facility_hours force row level security;
alter table public.facility_hour_exceptions enable row level security;
alter table public.facility_hour_exceptions force row level security;
alter table public.facility_contacts enable row level security;
alter table public.facility_contacts force row level security;
alter table public.facility_accreditations enable row level security;
alter table public.facility_accreditations force row level security;
alter table public.facility_public_info enable row level security;
alter table public.facility_public_info force row level security;
alter table public.facility_issues enable row level security;
alter table public.facility_issues force row level security;
alter table public.saved_facilities enable row level security;
alter table public.saved_facilities force row level security;

alter table public.advisories enable row level security;
alter table public.advisories force row level security;
alter table public.guides enable row level security;
alter table public.guides force row level security;
alter table public.guide_steps enable row level security;
alter table public.guide_steps force row level security;
alter table public.directory_entries enable row level security;
alter table public.directory_entries force row level security;
alter table public.content_revisions enable row level security;
alter table public.content_revisions force row level security;
alter table public.saved_guides enable row level security;
alter table public.saved_guides force row level security;

grant insert, update, delete on public.facilities, public.facility_services,
  public.facility_status, public.facility_hours, public.facility_hour_exceptions,
  public.facility_contacts, public.facility_accreditations,
  public.facility_public_info, public.facility_issues,
  public.advisories, public.guides, public.guide_steps,
  public.directory_entries
  to authenticated;

grant select on public.facility_status_events, public.facility_verifications,
  public.facility_operators, public.content_revisions
  to authenticated;

grant insert, update, delete on public.facility_verifications,
  public.facility_operators
  to authenticated;

grant insert on public.content_revisions to authenticated;

-- Tenancy and staff.
create policy lgus_public_read on public.lgus
  for select to anon, authenticated using (status = 'active');

create policy lgus_admin_write on public.lgus
  for all to authenticated
  using (private.has_lgu_role(id, array['lgu_admin']))
  with check (private.has_lgu_role(id, array['lgu_admin']));

create policy barangays_public_read on public.barangays
  for select to anon, authenticated using (true);

create policy barangays_lgu_write on public.barangays
  for all to authenticated
  using (private.has_lgu_role(lgu_id, array['lgu_admin', 'verifier']))
  with check (private.has_lgu_role(lgu_id, array['lgu_admin', 'verifier']));

create policy offices_public_read on public.offices
  for select to anon, authenticated using (status = 'active');

create policy offices_lgu_write on public.offices
  for all to authenticated
  using (private.has_lgu_role(lgu_id, array['lgu_admin']))
  with check (private.has_lgu_role(lgu_id, array['lgu_admin']));

create policy office_services_public_read on public.office_services
  for select to anon, authenticated using (true);

create policy office_services_admin_write on public.office_services
  for all to authenticated
  using (exists (
    select 1 from public.offices o
    where o.id = office_id
      and private.has_lgu_role(o.lgu_id, array['lgu_admin'])
  ))
  with check (exists (
    select 1 from public.offices o
    where o.id = office_id
      and private.has_lgu_role(o.lgu_id, array['lgu_admin'])
  ));

create policy staff_memberships_self_read on public.staff_memberships
  for select to authenticated
  using (user_id = (select auth.uid()));

create policy staff_memberships_admin_read on public.staff_memberships
  for select to authenticated
  using (private.has_lgu_role(lgu_id, array['lgu_admin']));

create policy staff_memberships_admin_write on public.staff_memberships
  for all to authenticated
  using (private.has_lgu_role(lgu_id, array['lgu_admin']))
  with check (private.has_lgu_role(lgu_id, array['lgu_admin']));

-- Identity.
create policy citizen_profiles_owner on public.citizen_profiles
  for all to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

create policy citizen_verifications_owner_read on public.citizen_verifications
  for select to authenticated
  using (user_id = (select auth.uid()));

create policy citizen_verifications_owner_insert on public.citizen_verifications
  for insert to authenticated
  with check (
    user_id = (select auth.uid())
    and status = 'pending'
  );

create policy citizen_verifications_verifier_read on public.citizen_verifications
  for select to authenticated
  using (private.has_lgu_role(lgu_id, array['verifier', 'lgu_admin']));

create policy citizen_verifications_verifier_write on public.citizen_verifications
  for update to authenticated
  using (private.has_lgu_role(lgu_id, array['verifier', 'lgu_admin']))
  with check (private.has_lgu_role(lgu_id, array['verifier', 'lgu_admin']));

create policy medical_profiles_owner on public.medical_profiles
  for all to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

create policy emergency_contacts_owner on public.emergency_contacts
  for all to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

create policy household_members_owner on public.household_members
  for all to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

-- Facility catalogue and live status.
create policy service_catalog_public_read on public.service_catalog
  for select to anon, authenticated using (true);

create policy service_catalog_admin_write on public.service_catalog
  for all to authenticated
  using (exists (
    select 1 from public.staff_memberships sm
    where sm.user_id = (select auth.uid())
      and sm.role = 'lgu_admin'
      and sm.status = 'active'
  ))
  with check (exists (
    select 1 from public.staff_memberships sm
    where sm.user_id = (select auth.uid())
      and sm.role = 'lgu_admin'
      and sm.status = 'active'
  ));

create policy facilities_public_read on public.facilities
  for select to anon, authenticated
  using (
    status = 'published'
    and public_listing
    and deleted_at is null
    and verification_status in ('lgu_verified', 'lgu_verified_with_live_status')
  );

create policy facilities_lgu_read on public.facilities
  for select to authenticated
  using (lgu_id in (select private.current_lgu_ids()));

create policy facilities_verifier_write on public.facilities
  for all to authenticated
  using (private.has_lgu_role(lgu_id, array['verifier', 'lgu_admin']))
  with check (private.has_lgu_role(lgu_id, array['verifier', 'lgu_admin']));

create policy facility_services_public_read on public.facility_services
  for select to anon, authenticated
  using (exists (
    select 1 from public.facilities f
    where f.id = facility_id
      and f.status = 'published'
      and f.public_listing
      and f.deleted_at is null
      and f.verification_status in ('lgu_verified', 'lgu_verified_with_live_status')
  ));

create policy facility_services_lgu_read on public.facility_services
  for select to authenticated
  using (exists (
    select 1 from public.facilities f
    where f.id = facility_id
      and f.lgu_id in (select private.current_lgu_ids())
  ));

create policy facility_services_write on public.facility_services
  for all to authenticated
  using (
    private.is_facility_operator(facility_id)
    or exists (
      select 1 from public.facilities f
      where f.id = facility_id
        and private.has_lgu_role(f.lgu_id, array['verifier', 'lgu_admin'])
    )
  )
  with check (
    private.is_facility_operator(facility_id)
    or exists (
      select 1 from public.facilities f
      where f.id = facility_id
        and private.has_lgu_role(f.lgu_id, array['verifier', 'lgu_admin'])
    )
  );

create policy facility_status_public_read on public.facility_status
  for select to anon, authenticated
  using (exists (
    select 1 from public.facilities f
    where f.id = facility_id
      and f.status = 'published'
      and f.public_listing
      and f.deleted_at is null
      and f.verification_status in ('lgu_verified', 'lgu_verified_with_live_status')
  ));

create policy facility_status_lgu_read on public.facility_status
  for select to authenticated
  using (exists (
    select 1 from public.facilities f
    where f.id = facility_id
      and f.lgu_id in (select private.current_lgu_ids())
  ));

create policy facility_status_write on public.facility_status
  for all to authenticated
  using (
    private.is_facility_operator(facility_id)
    or exists (
      select 1 from public.facilities f
      where f.id = facility_id
        and private.has_lgu_role(
          f.lgu_id,
          array['verifier', 'lgu_admin', 'command_dispatcher']
        )
    )
  )
  with check (
    private.is_facility_operator(facility_id)
    or exists (
      select 1 from public.facilities f
      where f.id = facility_id
        and private.has_lgu_role(
          f.lgu_id,
          array['verifier', 'lgu_admin', 'command_dispatcher']
        )
    )
  );

create policy facility_status_events_lgu_read on public.facility_status_events
  for select to authenticated
  using (exists (
    select 1 from public.facilities f
    where f.id = facility_id
      and f.lgu_id in (select private.current_lgu_ids())
  ));

create policy facility_verifications_lgu_read on public.facility_verifications
  for select to authenticated
  using (private.has_lgu_role(lgu_id, array['verifier', 'lgu_admin', 'office_manager']));

create policy facility_verifications_verifier_write on public.facility_verifications
  for all to authenticated
  using (private.has_lgu_role(lgu_id, array['verifier', 'lgu_admin']))
  with check (private.has_lgu_role(lgu_id, array['verifier', 'lgu_admin']));

create policy facility_operators_lgu_read on public.facility_operators
  for select to authenticated
  using (exists (
    select 1 from public.facilities f
    where f.id = facility_id
      and private.has_lgu_role(
        f.lgu_id,
        array['verifier', 'lgu_admin', 'office_manager']
      )
  ));

create policy facility_operators_verifier_write on public.facility_operators
  for all to authenticated
  using (exists (
    select 1 from public.facilities f
    where f.id = facility_id
      and private.has_lgu_role(f.lgu_id, array['verifier', 'lgu_admin'])
  ))
  with check (exists (
    select 1 from public.facilities f
    where f.id = facility_id
      and private.has_lgu_role(f.lgu_id, array['verifier', 'lgu_admin'])
  ));

create policy facility_hours_public_read on public.facility_hours
  for select to anon, authenticated
  using (exists (
    select 1 from public.facilities f
    where f.id = facility_id
      and f.status = 'published'
      and f.public_listing
      and f.deleted_at is null
  ));

create policy facility_hours_lgu_read on public.facility_hours
  for select to authenticated
  using (exists (
    select 1 from public.facilities f
    where f.id = facility_id
      and f.lgu_id in (select private.current_lgu_ids())
  ));

create policy facility_hours_write on public.facility_hours
  for all to authenticated
  using (
    private.is_facility_operator(facility_id)
    or exists (
      select 1 from public.facilities f
      where f.id = facility_id
        and private.has_lgu_role(f.lgu_id, array['verifier', 'lgu_admin'])
    )
  )
  with check (
    private.is_facility_operator(facility_id)
    or exists (
      select 1 from public.facilities f
      where f.id = facility_id
        and private.has_lgu_role(f.lgu_id, array['verifier', 'lgu_admin'])
    )
  );

create policy facility_hour_exceptions_public_read on public.facility_hour_exceptions
  for select to anon, authenticated
  using (exists (
    select 1 from public.facilities f
    where f.id = facility_id
      and f.status = 'published'
      and f.public_listing
      and f.deleted_at is null
  ));

create policy facility_hour_exceptions_lgu_read on public.facility_hour_exceptions
  for select to authenticated
  using (exists (
    select 1 from public.facilities f
    where f.id = facility_id
      and f.lgu_id in (select private.current_lgu_ids())
  ));

create policy facility_hour_exceptions_write on public.facility_hour_exceptions
  for all to authenticated
  using (
    private.is_facility_operator(facility_id)
    or exists (
      select 1 from public.facilities f
      where f.id = facility_id
        and private.has_lgu_role(f.lgu_id, array['verifier', 'lgu_admin'])
    )
  )
  with check (
    private.is_facility_operator(facility_id)
    or exists (
      select 1 from public.facilities f
      where f.id = facility_id
        and private.has_lgu_role(f.lgu_id, array['verifier', 'lgu_admin'])
    )
  );

create policy facility_contacts_public_read on public.facility_contacts
  for select to anon, authenticated
  using (exists (
    select 1 from public.facilities f
    where f.id = facility_id
      and f.status = 'published'
      and f.public_listing
      and f.deleted_at is null
  ));

create policy facility_contacts_lgu_read on public.facility_contacts
  for select to authenticated
  using (exists (
    select 1 from public.facilities f
    where f.id = facility_id
      and f.lgu_id in (select private.current_lgu_ids())
  ));

create policy facility_contacts_write on public.facility_contacts
  for all to authenticated
  using (exists (
    select 1 from public.facilities f
    where f.id = facility_id
      and private.has_lgu_role(f.lgu_id, array['verifier', 'lgu_admin', 'office_manager'])
  ))
  with check (exists (
    select 1 from public.facilities f
    where f.id = facility_id
      and private.has_lgu_role(f.lgu_id, array['verifier', 'lgu_admin', 'office_manager'])
  ));

create policy facility_accreditations_public_read on public.facility_accreditations
  for select to anon, authenticated
  using (exists (
    select 1 from public.facilities f
    where f.id = facility_id
      and f.status = 'published'
      and f.public_listing
      and f.deleted_at is null
  ));

create policy facility_accreditations_lgu_read on public.facility_accreditations
  for select to authenticated
  using (exists (
    select 1 from public.facilities f
    where f.id = facility_id
      and f.lgu_id in (select private.current_lgu_ids())
  ));

create policy facility_accreditations_write on public.facility_accreditations
  for all to authenticated
  using (exists (
    select 1 from public.facilities f
    where f.id = facility_id
      and private.has_lgu_role(f.lgu_id, array['verifier', 'lgu_admin'])
  ))
  with check (exists (
    select 1 from public.facilities f
    where f.id = facility_id
      and private.has_lgu_role(f.lgu_id, array['verifier', 'lgu_admin'])
  ));

create policy facility_public_info_public_read on public.facility_public_info
  for select to anon, authenticated
  using (
    status = 'published'
    and exists (
      select 1 from public.facilities f
      where f.id = facility_id
        and f.status = 'published'
        and f.public_listing
        and f.deleted_at is null
    )
  );

create policy facility_public_info_lgu_read on public.facility_public_info
  for select to authenticated
  using (exists (
    select 1 from public.facilities f
    where f.id = facility_id
      and f.lgu_id in (select private.current_lgu_ids())
  ));

create policy facility_public_info_write on public.facility_public_info
  for all to authenticated
  using (exists (
    select 1 from public.facilities f
    where f.id = facility_id
      and private.has_lgu_role(f.lgu_id, array['verifier', 'lgu_admin', 'office_manager'])
  ))
  with check (exists (
    select 1 from public.facilities f
    where f.id = facility_id
      and private.has_lgu_role(f.lgu_id, array['verifier', 'lgu_admin', 'office_manager'])
  ));

create policy facility_issues_owner_read on public.facility_issues
  for select to authenticated
  using (reporter_id = (select auth.uid()));

create policy facility_issues_owner_insert on public.facility_issues
  for insert to authenticated
  with check (reporter_id = (select auth.uid()));

create policy facility_issues_lgu_read on public.facility_issues
  for select to authenticated
  using (exists (
    select 1 from public.facilities f
    where f.id = facility_id
      and f.lgu_id in (select private.current_lgu_ids())
  ));

create policy facility_issues_lgu_write on public.facility_issues
  for update to authenticated
  using (exists (
    select 1 from public.facilities f
    where f.id = facility_id
      and private.has_lgu_role(
        f.lgu_id,
        array['verifier', 'lgu_admin', 'office_manager']
      )
  ))
  with check (exists (
    select 1 from public.facilities f
    where f.id = facility_id
      and private.has_lgu_role(
        f.lgu_id,
        array['verifier', 'lgu_admin', 'office_manager']
      )
  ));

create policy saved_facilities_owner on public.saved_facilities
  for all to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

-- Information content.
create policy advisories_public_read on public.advisories
  for select to anon, authenticated
  using (status = 'active' and deleted_at is null);

create policy advisories_lgu_read on public.advisories
  for select to authenticated
  using (lgu_id in (select private.current_lgu_ids()));

create policy advisories_lgu_write on public.advisories
  for all to authenticated
  using (private.has_lgu_role(lgu_id, array['verifier', 'lgu_admin', 'office_manager']))
  with check (private.has_lgu_role(lgu_id, array['verifier', 'lgu_admin', 'office_manager']));

create policy guides_public_read on public.guides
  for select to anon, authenticated
  using (status = 'published' and deleted_at is null);

create policy guides_lgu_read on public.guides
  for select to authenticated
  using (lgu_id in (select private.current_lgu_ids()));

create policy guides_lgu_write on public.guides
  for all to authenticated
  using (private.has_lgu_role(lgu_id, array['verifier', 'lgu_admin', 'office_manager']))
  with check (private.has_lgu_role(lgu_id, array['verifier', 'lgu_admin', 'office_manager']));

create policy guide_steps_public_read on public.guide_steps
  for select to anon, authenticated
  using (exists (
    select 1 from public.guides g
    where g.id = guide_id and g.status = 'published' and g.deleted_at is null
  ));

create policy guide_steps_lgu_read on public.guide_steps
  for select to authenticated
  using (exists (
    select 1 from public.guides g
    where g.id = guide_id and g.lgu_id in (select private.current_lgu_ids())
  ));

create policy guide_steps_lgu_write on public.guide_steps
  for all to authenticated
  using (exists (
    select 1 from public.guides g
    where g.id = guide_id
      and private.has_lgu_role(g.lgu_id, array['verifier', 'lgu_admin', 'office_manager'])
  ))
  with check (exists (
    select 1 from public.guides g
    where g.id = guide_id
      and private.has_lgu_role(g.lgu_id, array['verifier', 'lgu_admin', 'office_manager'])
  ));

create policy directory_entries_public_read on public.directory_entries
  for select to anon, authenticated
  using (status = 'published' and deleted_at is null);

create policy directory_entries_lgu_read on public.directory_entries
  for select to authenticated
  using (lgu_id in (select private.current_lgu_ids()));

create policy directory_entries_lgu_write on public.directory_entries
  for all to authenticated
  using (private.has_lgu_role(lgu_id, array['verifier', 'lgu_admin', 'office_manager']))
  with check (private.has_lgu_role(lgu_id, array['verifier', 'lgu_admin', 'office_manager']));

create policy content_revisions_lgu_read on public.content_revisions
  for select to authenticated
  using (lgu_id in (select private.current_lgu_ids()));

create policy content_revisions_staff_insert on public.content_revisions
  for insert to authenticated
  with check (lgu_id in (select private.current_lgu_ids()));

create policy saved_guides_owner on public.saved_guides
  for all to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));
