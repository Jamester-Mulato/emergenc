# Supabase Postgres with RLS and multi-tenant from day one

EmergenC had no backend. We chose Supabase Postgres (with Auth, Realtime,
Storage, and Edge Functions) and a schema where every tenant-scoped table carries
`lgu_id`, protected by row-level security. The access model is the hard part of a
two-sided government system, so putting it in the database makes a missing
application filter a non-event rather than a data leak. The schema stays plain
Postgres and can be self-hosted if the platform stops fitting.

**Considered options:** a custom API over Postgres (more control, but doubles the
surface area and still needs the same authorization work), and Firebase (fast
realtime, but a document model that fights offices, offers, assignments,
applications, and after-action reporting).

**Consequences:** RLS policies are security code and need their own test harness
(pgTAP in CI). Multi-step state transitions — verification decisions, dispatch,
break-glass medical access — run in Postgres functions so they stay atomic.
Edge Functions handle only external I/O such as push, SMS, signed uploads, and
scheduled delivery, and they call the same functions rather than writing tables
directly with the service role.
