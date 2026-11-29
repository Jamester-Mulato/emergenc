-- 911-first dispatch ownership.
alter table public.cases
  add column dispatch_owner text not null default 'lgu'
    check (dispatch_owner in ('911', 'lgu', 'partner')),
  add column handoff_channel text,
  add column external_ref text;

create index cases_dispatch_owner_idx
  on public.cases (lgu_id, dispatch_owner, status);

create or replace function public.set_case_dispatch(
  p_case_id bigint,
  p_dispatch_owner text,
  p_handoff_channel text default null,
  p_external_ref text default null
)
returns void
language plpgsql security definer
set search_path = ''
as $$
declare
  v_case public.cases%rowtype;
begin
  select * into v_case from public.cases where id = p_case_id for update;
  if not found then
    raise exception 'case not found';
  end if;

  if not private.is_case_owner(p_case_id)
     and not private.is_case_command_staff(p_case_id) then
    raise exception 'owner or command staff required';
  end if;

  if p_dispatch_owner not in ('911', 'lgu', 'partner') then
    raise exception 'invalid dispatch owner';
  end if;

  update public.cases
  set dispatch_owner = p_dispatch_owner,
      handoff_channel = p_handoff_channel,
      external_ref = p_external_ref,
      updated_at = now()
  where id = p_case_id;

  insert into public.case_events (case_id, event_type, actor_id, payload)
  values (
    p_case_id,
    'dispatch_owner_set',
    auth.uid(),
    jsonb_build_object(
      'dispatch_owner', p_dispatch_owner,
      'handoff_channel', p_handoff_channel,
      'external_ref', p_external_ref
    )
  );

  if p_dispatch_owner = '911' then
    insert into public.case_updates (case_id, author_type, kind, body, visibility)
    values (
      p_case_id,
      'system',
      'status',
      '911 is the dispatch owner. The LGU is coordinating support.',
      'citizen'
    );
  end if;
end;
$$;

revoke execute on function public.set_case_dispatch(bigint, text, text, text)
  from public;
grant execute on function public.set_case_dispatch(bigint, text, text, text)
  to authenticated, service_role;
