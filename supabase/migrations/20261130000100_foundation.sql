-- Foundation: extensions, private schema, shared helper functions.
create extension if not exists pgcrypto;
create extension if not exists pg_trgm;

create schema if not exists private;
revoke all on schema private from public;
grant usage on schema private to anon, authenticated, service_role;

create or replace function private.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create or replace function private.normalize_name(p_name text)
returns text
language plpgsql
immutable
set search_path = ''
as $$
declare
  v text;
begin
  v := lower(coalesce(p_name, ''));
  v := regexp_replace(v, '[^a-z0-9]+', ' ', 'g');
  v := regexp_replace(
    v,
    '\m(hospital|center|centre|incorporated|inc|corp|corporation)\M',
    ' ',
    'g'
  );
  v := regexp_replace(v, '\s+', ' ', 'g');
  v := btrim(v);
  v := regexp_replace(v, '^city of ', '');
  return nullif(btrim(v), '');
end;
$$;
