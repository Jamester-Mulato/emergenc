-- Routing contract: a road route from the citizen to a facility entrance.
--
-- This is geographic guidance to care. It is not dispatch, it does not assign a
-- responder and it does not track anyone.
--
-- The provider request itself runs in a trusted server function / edge function
-- holding the provider token. This table only caches valid provider responses and
-- records explicit failures so the app can say "route unavailable" honestly.

create table public.route_cache (
  id bigint generated always as identity primary key,
  origin_lat numeric(9, 6) not null check (origin_lat between -90 and 90),
  origin_lng numeric(9, 6) not null check (origin_lng between -180 and 180),
  destination_lat numeric(9, 6) not null
    check (destination_lat between -90 and 90),
  destination_lng numeric(9, 6) not null
    check (destination_lng between -180 and 180),
  provider text not null default 'mapbox',
  profile text not null default 'driving'
    check (profile in ('driving', 'walking', 'cycling')),
  provider_route_id text,
  geometry jsonb,
  distance_m integer check (distance_m is null or distance_m >= 0),
  duration_s integer check (duration_s is null or duration_s >= 0),
  instructions jsonb,
  fetched_at timestamptz not null default now(),
  expires_at timestamptz not null,
  created_at timestamptz not null default now(),
  unique (
    provider, profile,
    origin_lat, origin_lng, destination_lat, destination_lng
  ),
  check (expires_at > fetched_at),
  check (geometry is null or jsonb_typeof(geometry) = 'object')
);

create index route_cache_expiry_idx on public.route_cache (expires_at);

alter table public.route_cache enable row level security;
alter table public.route_cache force row level security;

-- Any signed-in caller may read a still-valid cached route. Writes are made by
-- the server-side routing function, not by the app.
create policy route_cache_valid_read on public.route_cache
  for select to authenticated
  using (expires_at > now());

comment on table public.route_cache is
  'Provider-derived road routes only. A route is never synthesised here; a '
  'failed request returns a failure state to the caller instead of a line.';

grant select on public.route_cache to authenticated;
grant usage, select on all sequences in schema public to authenticated;
