-- Notifications, outbox, and the triggers that keep status and revisions honest.
create table public.device_tokens (
  id bigint generated always as identity primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  token text not null,
  platform text not null check (platform in ('android', 'ios', 'web')),
  last_seen_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  unique (user_id, token)
);

create index device_tokens_user_id_idx on public.device_tokens (user_id);

create table public.notifications (
  id bigint generated always as identity primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  kind text not null
    check (kind in ('facility_status', 'facility_stale', 'verification',
                    'advisory', 'case', 'application', 'system')),
  title text not null,
  body text not null,
  entity_type text,
  entity_id bigint,
  read_at timestamptz,
  created_at timestamptz not null default now()
);

create index notifications_user_idx
  on public.notifications (user_id, created_at desc);
create index notifications_unread_idx
  on public.notifications (user_id, created_at desc)
  where read_at is null;

create table public.notification_outbox (
  id bigint generated always as identity primary key,
  channel text not null check (channel in ('push', 'sms', 'email')),
  recipient text not null,
  template text not null,
  payload jsonb not null default '{}'::jsonb,
  status text not null default 'pending'
    check (status in ('pending', 'sent', 'failed')),
  attempts integer not null default 0,
  next_attempt_at timestamptz not null default now(),
  created_at timestamptz not null default now()
);

create index notification_outbox_due_idx
  on public.notification_outbox (next_attempt_at)
  where status = 'pending';

alter table public.device_tokens enable row level security;
alter table public.device_tokens force row level security;
alter table public.notifications enable row level security;
alter table public.notifications force row level security;
alter table public.notification_outbox enable row level security;
alter table public.notification_outbox force row level security;

create policy device_tokens_owner on public.device_tokens
  for all to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

create policy notifications_owner_read on public.notifications
  for select to authenticated
  using (user_id = (select auth.uid()));

create policy notifications_owner_update on public.notifications
  for update to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

grant select, update on public.notifications to authenticated;
grant select, insert, update, delete on public.device_tokens to authenticated;

-- Fill expiry defaults so a client can send only the new status.
create or replace function private.set_facility_status_defaults()
returns trigger
language plpgsql
as $$
begin
  if new.er_status = 'unknown' then
    new.er_reported_at = null;
    new.er_expires_at = null;
  else
    new.er_reported_at = coalesce(new.er_reported_at, now());
    new.er_expires_at = coalesce(new.er_expires_at, new.er_reported_at + interval '45 minutes');
  end if;

  if new.ambulance_status = 'unknown' then
    new.ambulance_reported_at = null;
    new.ambulance_expires_at = null;
  else
    new.ambulance_reported_at = coalesce(new.ambulance_reported_at, now());
    new.ambulance_expires_at = coalesce(
      new.ambulance_expires_at,
      new.ambulance_reported_at + interval '15 minutes'
    );
  end if;

  if new.bed_available is null then
    new.bed_reported_at = null;
    new.bed_expires_at = null;
  else
    new.bed_reported_at = coalesce(new.bed_reported_at, now());
    new.bed_expires_at = coalesce(
      new.bed_expires_at,
      new.bed_reported_at + interval '60 minutes'
    );
  end if;

  if new.override_status is null then
    new.override_reported_at = null;
    new.override_expires_at = null;
  else
    new.override_reported_at = coalesce(new.override_reported_at, now());
    new.override_expires_at = coalesce(
      new.override_expires_at,
      new.override_reported_at + interval '60 minutes'
    );
  end if;

  return new;
end;
$$;

create trigger facility_status_defaults
  before insert or update on public.facility_status
  for each row execute function private.set_facility_status_defaults();

create or replace function private.on_facility_status_change()
returns trigger
language plpgsql security definer
set search_path = ''
as $$
declare
  v_event text;
  v_label text;
begin
  if tg_op = 'INSERT' then
    v_event := case when new.override_status is not null then 'override' else 'report' end;

    insert into public.facility_status_events (
      facility_id, event_type, er_status, ambulance_status, bed_available,
      note, source, reported_by, reported_at
    ) values (
      new.facility_id, v_event, new.er_status, new.ambulance_status,
      new.bed_available, new.note, new.er_source, new.updated_by, now()
    );

    if new.er_status in ('divert', 'limited', 'closed') then
      v_label := case new.er_status
        when 'divert' then 'ER on divert'
        when 'limited' then 'ER limited'
        when 'closed' then 'ER closed'
      end;

      insert into public.notifications (
        user_id, kind, title, body, entity_type, entity_id
      )
      select sf.user_id, 'facility_status', 'ER status changed', v_label,
             'facility', new.facility_id
      from public.saved_facilities sf
      where sf.facility_id = new.facility_id;

      insert into public.notification_outbox (
        channel, recipient, template, payload
      )
      select 'push', sf.user_id::text, 'facility_status',
             jsonb_build_object(
               'facility_id', new.facility_id,
               'status', new.er_status,
               'label', v_label
             )
      from public.saved_facilities sf
      where sf.facility_id = new.facility_id;
    end if;

    if new.override_status is not null then
      insert into public.notifications (
        user_id, kind, title, body, entity_type, entity_id
      )
      select sf.user_id, 'facility_status', 'Facility status override',
             coalesce(new.override_reason, 'Command override'),
             'facility', new.facility_id
      from public.saved_facilities sf
      where sf.facility_id = new.facility_id;

      insert into public.notification_outbox (
        channel, recipient, template, payload
      )
      select 'push', sf.user_id::text, 'facility_override',
             jsonb_build_object(
               'facility_id', new.facility_id,
               'status', new.override_status,
               'reason', new.override_reason
             )
      from public.saved_facilities sf
      where sf.facility_id = new.facility_id;
    end if;
  else
    if new.override_status is distinct from old.override_status
       and new.override_status is not null then
      v_event := 'override';
    else
      v_event := 'report';
    end if;

    insert into public.facility_status_events (
      facility_id, event_type, er_status, ambulance_status, bed_available,
      note, source, reported_by, reported_at
    ) values (
      new.facility_id, v_event, new.er_status, new.ambulance_status,
      new.bed_available, new.note, new.er_source, new.updated_by, now()
    );

    if new.er_status is distinct from old.er_status
       and new.er_status in ('divert', 'limited', 'closed') then
      v_label := case new.er_status
        when 'divert' then 'ER on divert'
        when 'limited' then 'ER limited'
        when 'closed' then 'ER closed'
      end;

      insert into public.notifications (
        user_id, kind, title, body, entity_type, entity_id
      )
      select sf.user_id, 'facility_status', 'ER status changed', v_label,
             'facility', new.facility_id
      from public.saved_facilities sf
      where sf.facility_id = new.facility_id;

      insert into public.notification_outbox (
        channel, recipient, template, payload
      )
      select 'push', sf.user_id::text, 'facility_status',
             jsonb_build_object(
               'facility_id', new.facility_id,
               'status', new.er_status,
               'label', v_label
             )
      from public.saved_facilities sf
      where sf.facility_id = new.facility_id;
    end if;

    if new.override_status is distinct from old.override_status
       and new.override_status is not null then
      insert into public.notifications (
        user_id, kind, title, body, entity_type, entity_id
      )
      select sf.user_id, 'facility_status', 'Facility status override',
             coalesce(new.override_reason, 'Command override'),
             'facility', new.facility_id
      from public.saved_facilities sf
      where sf.facility_id = new.facility_id;

      insert into public.notification_outbox (
        channel, recipient, template, payload
      )
      select 'push', sf.user_id::text, 'facility_override',
             jsonb_build_object(
               'facility_id', new.facility_id,
               'status', new.override_status,
               'reason', new.override_reason
             )
      from public.saved_facilities sf
      where sf.facility_id = new.facility_id;
    end if;
  end if;

  return new;
end;
$$;

create trigger facility_status_changed
  after insert or update on public.facility_status
  for each row execute function private.on_facility_status_change();

create or replace function private.on_content_publish()
returns trigger
language plpgsql security definer
set search_path = ''
as $$
declare
  v_entity text;
begin
  v_entity := case tg_table_name
    when 'facilities' then 'facility'
    when 'advisories' then 'advisory'
    when 'guides' then 'guide'
    when 'directory_entries' then 'directory_entry'
  end;

  if new.status in ('published', 'scheduled', 'active') then
    if tg_op = 'INSERT'
       or to_jsonb(new) is distinct from to_jsonb(old) then
      insert into public.content_revisions (
        lgu_id, entity_type, entity_id, revision, snapshot, actor_id
      ) values (
        new.lgu_id, v_entity, new.id, new.version, to_jsonb(new), auth.uid()
      );
    end if;
  end if;

  return new;
end;
$$;

create trigger facilities_content_revision
  after insert or update on public.facilities
  for each row execute function private.on_content_publish();

create trigger advisories_content_revision
  after insert or update on public.advisories
  for each row execute function private.on_content_publish();

create trigger guides_content_revision
  after insert or update on public.guides
  for each row execute function private.on_content_publish();

create trigger directory_entries_content_revision
  after insert or update on public.directory_entries
  for each row execute function private.on_content_publish();

create or replace function private.on_verification_change()
returns trigger
language plpgsql security definer
set search_path = ''
as $$
begin
  if tg_op = 'UPDATE'
     and new.status is distinct from old.status
     and new.status in ('approved', 'rejected', 'expired') then
    insert into public.notifications (
      user_id, kind, title, body, entity_type, entity_id
    ) values (
      new.user_id,
      'verification',
      'Verification ' || new.status,
      case new.status
        when 'approved' then 'Your identity verification was approved.'
        when 'rejected' then 'Your identity verification was rejected.'
        when 'expired' then 'Your identity verification expired.'
      end,
      'citizen_verification',
      new.id
    );

    insert into public.notification_outbox (
      channel, recipient, template, payload
    ) values (
      'push',
      new.user_id::text,
      'verification_' || new.status,
      jsonb_build_object('verification_id', new.id, 'status', new.status)
    );
  end if;

  return new;
end;
$$;

create trigger citizen_verifications_notify
  after update on public.citizen_verifications
  for each row execute function private.on_verification_change();

create or replace function private.mark_stale_facility_status()
returns integer
language plpgsql security definer
set search_path = ''
as $$
declare
  v_ids bigint[];
begin
  with stale as (
    update public.facility_status
    set er_status = 'unknown',
        er_source = 'stale',
        updated_at = now()
    where er_status <> 'unknown'
      and er_expires_at is not null
      and er_expires_at <= now()
    returning facility_id
  )
  select array_agg(facility_id) into v_ids from stale;

  if v_ids is null then
    return 0;
  end if;

  insert into public.facility_status_events (
    facility_id, event_type, er_status, note, source, reported_at
  )
  select unnest(v_ids), 'stale', 'unknown', 'ER status expired', 'system', now();

  insert into public.notifications (
    user_id, kind, title, body, entity_type, entity_id
  )
  select distinct fo.user_id, 'facility_stale', 'Facility status is stale',
         'Please confirm the ER status for your facility.',
         'facility', fo.facility_id
  from public.facility_operators fo
  where fo.status = 'active'
    and fo.facility_id = any (v_ids);

  return coalesce(array_length(v_ids, 1), 0);
end;
$$;

grant execute on function private.mark_stale_facility_status()
  to authenticated, service_role;
