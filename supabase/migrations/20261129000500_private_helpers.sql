-- Security-definer helpers for RLS and display views.
create or replace function private.is_anonymous()
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select coalesce((auth.jwt() ->> 'is_anonymous')::boolean, false);
$$;

create or replace function private.current_lgu_ids()
returns setof bigint
language sql stable security definer
set search_path = ''
as $$
  select sm.lgu_id
  from public.staff_memberships sm
  where sm.user_id = auth.uid()
    and sm.status = 'active';
$$;

create or replace function private.office_ids_for_current_user()
returns setof bigint
language sql stable security definer
set search_path = ''
as $$
  select sm.office_id
  from public.staff_memberships sm
  where sm.user_id = auth.uid()
    and sm.status = 'active'
    and sm.office_id is not null;
$$;

create or replace function private.has_lgu_role(p_lgu_id bigint, p_roles text[])
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.staff_memberships sm
    where sm.user_id = auth.uid()
      and sm.lgu_id = p_lgu_id
      and sm.status = 'active'
      and sm.role = any (p_roles)
  );
$$;

create or replace function private.is_office_member(p_office_id bigint)
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.staff_memberships sm
    where sm.user_id = auth.uid()
      and sm.office_id = p_office_id
      and sm.status = 'active'
  );
$$;

create or replace function private.is_command_staff(p_lgu_id bigint)
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select private.has_lgu_role(
    p_lgu_id,
    array['lgu_admin', 'command_dispatcher']::text[]
  );
$$;

create or replace function private.is_verified_citizen()
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.citizen_verifications cv
    where cv.user_id = auth.uid()
      and cv.status = 'approved'
      and (cv.expires_at is null or cv.expires_at > now())
  );
$$;

create or replace function private.is_facility_operator(p_facility_id bigint)
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.facility_operators fo
    where fo.facility_id = p_facility_id
      and fo.user_id = auth.uid()
      and fo.status = 'active'
  );
$$;

create or replace function private.freshness_state(
  p_reported_at timestamptz,
  p_expires_at timestamptz,
  p_fresh_seconds integer default 900
)
returns text
language sql stable
as $$
  select case
    when p_reported_at is null then 'unknown'
    when p_expires_at is null or p_expires_at <= now() then 'stale'
    when p_reported_at >= now() - make_interval(secs => p_fresh_seconds) then 'fresh'
    else 'aging'
  end;
$$;

-- Geo helpers: latitude/longitude plus GeoJSON boundaries, no PostGIS required.
create or replace function private.geo_point_in_ring(
  p_lng double precision,
  p_lat double precision,
  p_ring jsonb
)
returns boolean
language plpgsql immutable
as $$
declare
  n integer;
  i integer;
  j integer;
  xi double precision;
  yi double precision;
  xj double precision;
  yj double precision;
  inside boolean := false;
begin
  if p_ring is null or jsonb_typeof(p_ring) <> 'array' then
    return false;
  end if;
  n := jsonb_array_length(p_ring);
  if n < 3 then
    return false;
  end if;

  j := n - 1;
  for i in 0 .. n - 1 loop
    xi := (p_ring -> i ->> 0)::double precision;
    yi := (p_ring -> i ->> 1)::double precision;
    xj := (p_ring -> j ->> 0)::double precision;
    yj := (p_ring -> j ->> 1)::double precision;

    if ((yi > p_lat) <> (yj > p_lat))
       and (p_lng < (xj - xi) * (p_lat - yi) / (yj - yi) + xi) then
      inside := not inside;
    end if;

    j := i;
  end loop;

  return inside;
end;
$$;

create or replace function private.geo_polygon_contains(
  p_lng double precision,
  p_lat double precision,
  p_polygon jsonb
)
returns boolean
language plpgsql immutable
as $$
declare
  ring_index integer;
  ring_count integer;
begin
  if p_polygon is null or jsonb_typeof(p_polygon) <> 'array' then
    return false;
  end if;

  ring_count := jsonb_array_length(p_polygon);
  if ring_count = 0 then
    return false;
  end if;

  if not private.geo_point_in_ring(p_lng, p_lat, p_polygon -> 0) then
    return false;
  end if;

  for ring_index in 1 .. ring_count - 1 loop
    if private.geo_point_in_ring(p_lng, p_lat, p_polygon -> ring_index) then
      return false;
    end if;
  end loop;

  return true;
end;
$$;

create or replace function private.geo_point_in_geojson(
  p_lat double precision,
  p_lng double precision,
  p_geojson jsonb
)
returns boolean
language plpgsql immutable
as $$
declare
  geo_type text;
  coords jsonb;
  polygon_index integer;
begin
  if p_geojson is null then
    return false;
  end if;

  geo_type := p_geojson ->> 'type';
  coords := p_geojson -> 'coordinates';

  if geo_type = 'Polygon' then
    return private.geo_polygon_contains(p_lng, p_lat, coords);
  end if;

  if geo_type = 'MultiPolygon' then
    if coords is null or jsonb_typeof(coords) <> 'array' then
      return false;
    end if;
    for polygon_index in 0 .. jsonb_array_length(coords) - 1 loop
      if private.geo_polygon_contains(p_lng, p_lat, coords -> polygon_index) then
        return true;
      end if;
    end loop;
  end if;

  return false;
end;
$$;

create or replace function private.geo_distance_km(
  p_lat1 double precision,
  p_lng1 double precision,
  p_lat2 double precision,
  p_lng2 double precision
)
returns double precision
language sql immutable
as $$
  select 6371.0 * 2.0 * asin(
    least(1.0, sqrt(
      power(sin(radians((p_lat2 - p_lat1) / 2.0)), 2) +
      cos(radians(p_lat1)) * cos(radians(p_lat2)) *
      power(sin(radians((p_lng2 - p_lng1) / 2.0)), 2)
    ))
  );
$$;

grant usage on schema private to anon, authenticated, service_role;
revoke execute on all functions in schema private from public;
grant execute on all functions in schema private to anon, authenticated, service_role;
