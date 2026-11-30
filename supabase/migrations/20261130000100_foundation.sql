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

create or replace function private.safe_date(p_text text)
returns date
language plpgsql
immutable
set search_path = ''
as $$
begin
  if p_text is null or btrim(p_text) = '' then
    return null;
  end if;
  return p_text::date;
exception when others then
  return null;
end;
$$;

create or replace function private.safe_numeric(p_text text)
returns double precision
language plpgsql
immutable
set search_path = ''
as $$
begin
  if p_text is null or btrim(p_text) = '' then
    return null;
  end if;
  return p_text::double precision;
exception when others then
  return null;
end;
$$;

create or replace function private.effective_deadline(
  p_snapshot jsonb,
  p_working date
)
returns date
language sql
immutable
set search_path = ''
as $$
  select case
    when p_snapshot is null then p_working
    else private.safe_date(p_snapshot ->> 'application_deadline')
  end;
$$;

