-- Remove the superseded coordination subsystem from the current product scope.
--
-- EmergenC is a verified healthcare facility information, navigation, and
-- assistance-discovery platform. Cases, offers, assignments, dispatch, units,
-- crews, unit positions, case timelines, medical case snapshots, SLA dispatch
-- policies, responder availability, emergency request queues, and
-- response-progress notifications are out of scope and must not exist in the
-- schema or API.
--
-- Migrations 20261129001100 through 20261129001900 (and the coordination parts
-- of 20261129002000) remain in the tree as immutable history only. This
-- forward migration removes the objects they created. Do not build on them.
--
-- No valid facility, assistance, or content table holds a foreign key into the
-- coordination tables, so removing them does not cascade into current data.

-- 1. Stop the coordination sweeps before their functions disappear.
do $$
declare
  v_jobid bigint;
begin
  if exists (select 1 from pg_namespace where nspname = 'cron')
     and to_regclass('cron.job') is not null then
    for v_jobid in
      select jobid
      from cron.job
      where jobname in ('emergenc-expire-offers', 'emergenc-check-sla')
    loop
      perform cron.unschedule(v_jobid);
    end loop;
  end if;
end $$;

-- 2. Read models built on the coordination tables.
drop view if exists public.public_case_thread;
drop view if exists public.lgu_case_queue;
drop view if exists public.responder_case;
drop view if exists public.case_map;

-- 3. Drop the two deferred cases -> offer/assignment links and the
--    units -> cases link. These are the only foreign keys that would make the
--    dependency-ordered table drops below impossible; removing them explicitly
--    avoids CASCADE, which could silently drop objects outside this scope.
alter table if exists public.cases
  drop constraint if exists cases_current_offer_fk;
alter table if exists public.cases
  drop constraint if exists cases_current_assignment_fk;
alter table if exists public.units
  drop constraint if exists units_current_case_id_fkey;

-- 4. Tables in dependency order: children before cases, children before units.
--    No CASCADE is needed after step 3.
drop table if exists public.case_attachments;
drop table if exists public.case_links;
drop table if exists public.case_events;
drop table if exists public.case_updates;
drop table if exists public.unit_positions_default;
drop table if exists public.unit_positions;
drop table if exists public.unit_current_position;
drop table if exists public.unit_crew;
drop table if exists public.case_medical_snapshots;
drop table if exists public.medical_access_grants;
drop table if exists public.data_access_log;
drop table if exists public.case_assignments;
drop table if exists public.case_offers;
drop table if exists public.cases;
drop table if exists public.units;
drop table if exists public.sla_policies;

-- 5. Public dispatch/case RPCs and private coordination helpers.
drop function if exists public.create_case(
  text, text, text, text, text, double precision, double precision, numeric,
  bigint, boolean, text, text, text[], boolean, text
);
drop function if exists public.claim_guest_cases();
drop function if exists public.triage_case(bigint, bigint, text);
drop function if exists public.offer_case(bigint, bigint, bigint, integer);
drop function if exists public.accept_offer(bigint);
drop function if exists public.decline_offer(bigint, text);
drop function if exists public.assign_case(bigint, bigint, bigint, text);
drop function if exists public.transition_case(bigint, text, text);
drop function if exists public.cancel_case(bigint, text);
drop function if exists public.escalate_case(bigint, text);
drop function if exists public.expire_offers();
drop function if exists public.check_sla_breaches();
drop function if exists public.update_unit_position(
  bigint, bigint, double precision, double precision, double precision,
  double precision, numeric
);
drop function if exists public.add_case_update(bigint, text, text, text);
drop function if exists public.grant_medical_access(bigint, text);
drop function if exists public.revoke_medical_consent(bigint);
drop function if exists public.set_case_dispatch(bigint, text, text, text);

drop function if exists private.next_case_code();
drop function if exists private.default_lgu_id();
drop function if exists private.resolve_case_tenant(
  bigint, double precision, double precision
);
drop function if exists private.pick_primary_office(bigint, text);
drop function if exists private.case_sla_seconds(bigint, bigint, text, text);
drop function if exists private.is_case_owner(bigint);
drop function if exists private.is_case_command_staff(bigint);
drop function if exists private.is_case_office_member(bigint);
drop function if exists private.is_case_responder(bigint);
drop function if exists private.is_case_participant(bigint);
drop function if exists private.has_active_medical_grant(bigint);
drop function if exists private.is_unit_crew(bigint);
drop function if exists private.is_unit_participant(bigint);
drop function if exists private.notify_user(uuid, text, text, text, text, bigint);
drop function if exists private.notify_case_owner(bigint, text, text);
drop function if exists private.notify_office(bigint, text, text, bigint);
drop function if exists private.notify_command(bigint, text, text, bigint);
drop function if exists private.end_case_assignments(bigint, text);
drop function if exists private.set_case_unit_status(bigint, text);
drop function if exists private.case_transition_allowed(text, text);
drop function if exists private.enforce_case_phone();
drop function if exists private.is_command_staff(bigint);

-- 6. Case code sequence (the table default that used it is gone).
drop sequence if exists public.case_code_seq;

-- 7. Notification kinds: no case or application workflow remains.
delete from public.notifications where kind in ('case', 'application');
alter table public.notifications
  drop constraint if exists notifications_kind_check;
alter table public.notifications
  add constraint notifications_kind_check
  check (kind in ('facility_status', 'facility_stale', 'verification',
                  'advisory', 'system'));

-- 8. Staff roles: keep only the roles used by the LGU verifier and facility
--    operator ends. Existing coordination roles are folded into the closest
--    valid role where that does not collide with an existing membership;
--    leftovers are removed so the new CHECK cannot fail.
update public.staff_memberships sm
set role = 'lgu_admin'
where sm.role = 'command_dispatcher'
  and not exists (
    select 1
    from public.staff_memberships x
    where x.user_id = sm.user_id
      and x.lgu_id = sm.lgu_id
      and x.role = 'lgu_admin'
      and x.office_id is not distinct from sm.office_id
  );
delete from public.staff_memberships where role = 'command_dispatcher';

update public.staff_memberships sm
set role = 'office_staff'
where sm.role = 'responder'
  and sm.office_id is not null
  and not exists (
    select 1
    from public.staff_memberships x
    where x.user_id = sm.user_id
      and x.lgu_id = sm.lgu_id
      and x.role = 'office_staff'
      and x.office_id = sm.office_id
  );
delete from public.staff_memberships where role = 'responder';

alter table public.staff_memberships
  drop constraint if exists staff_memberships_role_check;
alter table public.staff_memberships
  add constraint staff_memberships_role_check
  check (role in ('lgu_admin', 'office_manager', 'office_staff', 'verifier'));

-- 9. Recreate the facility-status write policy from
--    20261129000600_rls.sql without the removed command_dispatcher role.
drop policy if exists facility_status_write on public.facility_status;

create policy facility_status_write on public.facility_status
  for all to authenticated
  using (
    private.is_facility_operator(facility_id)
    or exists (
      select 1 from public.facilities f
      where f.id = facility_id
        and private.has_lgu_role(
          f.lgu_id,
          array['verifier', 'lgu_admin', 'office_manager']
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
          array['verifier', 'lgu_admin', 'office_manager']
        )
    )
  );
