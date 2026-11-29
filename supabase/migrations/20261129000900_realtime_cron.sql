-- Realtime publication and scheduled maintenance.
-- Supabase provides supabase_realtime and pg_cron in production; this migration
-- is a no-op locally when they are absent.

do $$
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
    alter publication supabase_realtime add table
      public.advisories,
      public.facility_status,
      public.facilities,
      public.notifications;
  end if;
end $$;

do $$
begin
  if exists (select 1 from pg_extension where extname = 'pg_cron') then
    perform cron.schedule(
      'emergenc-mark-stale-facility-status',
      '*/5 * * * *',
      'select private.mark_stale_facility_status();'
    );
  end if;
end $$;
