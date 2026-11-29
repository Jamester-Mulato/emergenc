-- Schedule the coordination sweeps when pg_cron is available.
do $$
begin
  if exists (select 1 from pg_extension where extname = 'pg_cron') then
    if not exists (
      select 1 from cron.job where jobname = 'emergenc-expire-offers'
    ) then
      perform cron.schedule(
        'emergenc-expire-offers',
        '* * * * *',
        'select public.expire_offers();'
      );
    end if;

    if not exists (
      select 1 from cron.job where jobname = 'emergenc-check-sla'
    ) then
      perform cron.schedule(
        'emergenc-check-sla',
        '* * * * *',
        'select public.check_sla_breaches();'
      );
    end if;
  end if;
end $$;
