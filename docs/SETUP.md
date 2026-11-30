# EmergenC — Hosted Setup

This is the setup checklist for running EmergenC against a real Supabase
project. It covers only what the code actually reads.

## What runs where

| Piece | Build | Backend |
|---|---|---|
| LGU dashboard (Facilities / Assistance / Settings) | Flutter **web** | Supabase Auth + PostgREST + RLS |
| Citizen app (Care / Map / Assistance / You / SOS) | Flutter **Android/iOS** | Supabase PostgREST public views |
| DeepSearch | LGU web → Edge Function | Supabase Edge Function `deepsearch` + search/extraction providers |
| Offline SOS guidance | Bundled in the app | None |
| Offline videos | Bundled media cache in app documents | Supabase Storage `media` bucket |

The web build boots into the **LGU console**. The mobile build boots into the
**citizen app**. They are not the same surface.

Docker is **not required** for the hosted path. It is only needed if you want to
run the full Supabase stack locally (`supabase start`) or serve functions
locally (`supabase functions serve`).

---

## 0. Checklist

- [ ] Create Supabase project
- [ ] Apply migrations
- [ ] Create the first LGU administrator
- [ ] Disable public sign-ups
- [ ] Deploy the `deepsearch` Edge Function
- [ ] Set DeepSearch provider secrets
- [ ] Build web with `SUPABASE_URL` + `SUPABASE_ANON_KEY`
- [ ] Build mobile with the same defines
- [ ] Optional: enable `pg_cron`
- [ ] Optional: add a Mapbox token
- [ ] Optional: upload approved videos and insert media rows

Minimum to see live LGU + citizen data: steps 1–4 and 7–8.

Minimum to use DeepSearch: steps 5–6.

---

## 1. Supabase project

Create a project at <https://supabase.com/dashboard>. Pick the region closest to
the LGU (Singapore is the usual choice for the Philippines). Save the database
password; the CLI asks for it when linking.

Collect:

| Value | Where |
|---|---|
| Project URL, e.g. `https://abcdefgh.supabase.co` | Project Settings → API |
| Project ref, e.g. `abcdefgh` | Project Settings → General |
| **Legacy anon key** (`eyJ...`) | Project Settings → API → Legacy API keys → `anon` `public` |

> **Use the legacy anon key, not the new `sb_publishable_...` key.** The Flutter
> client sends the key in both the `apikey` and `Authorization: Bearer` headers.
> New publishable keys are not JWTs and must not be sent as bearer tokens. The
> legacy anon JWT is the tested path. The anon key is public by design; it is safe
> in the app binary. Never put the `service_role` or secret key in the app.

### Disable public sign-ups

Authentication → Sign In / Providers → Email:

- Turn **off** “Allow new users to sign up”. EmergenC has no citizen accounts;
  citizens read anonymously.
- Keep email/password enabled for LGU accounts.

---

## 2. Apply the database

From the repository root:

```powershell
npx supabase login
npx supabase link --project-ref <PROJECT_REF>
npx supabase db push
```

`db push` applies everything in `supabase/migrations/` in filename order. It does
**not** apply `supabase/seed.sql`. Do not run the seed on a hosted project: it
creates local-only test users with no usable password.

The migrations create:

- `public.profiles`, `facilities`, `assistance`, `sources`, `verification_history`,
  `deepsearch_searches`, `deepsearch_results`, `media_resources`
- `private` helper functions and RLS policies
- `public.public_facilities`, `public.public_assistance`,
  `public.public_media_resources`, `public.lgu_facilities`,
  `public.lgu_assistance`, `public.operator_facility`
- Storage buckets `facility-images`, `media`, `avatars` (public read; admin/owner
  write)
- The lifecycle, duplicate/merge, freshness, and expiry RPCs

If `db push` reports that the `storage` schema is missing, the project was not
fully provisioned; create a fresh Supabase project. The migration is a no-op
only for the local PostgreSQL test cluster.

### Optional but recommended: `pg_cron`

Enable it **before** `db push` if you can:

Dashboard → Database → Extensions → enable `pg_cron`.

The migration schedules `emergenc-expire-assistance` at `15 0 * * *` (UTC) when
the extension exists. If you enabled it afterwards, run:

```sql
select cron.schedule(
  'emergenc-expire-assistance',
  '15 0 * * *',
  'select private.expire_due_assistance()'
);
```

Expiry still runs when the LGU dashboard loads, and the public view filters past
deadlines, so this is a safety net rather than a hard requirement.

---

## 3. Create the first LGU administrator

There is no self-serve first-admin flow. Create the auth user, then add the
profile.

1. Dashboard → Authentication → Users → **Add user**.
2. Enter the officer's email and a strong password.
3. Enable **Auto Confirm User** (otherwise password login fails with
   “Email not confirmed”).
4. Copy the new user's UUID.
5. Run this in the SQL editor:

```sql
insert into public.profiles (user_id, full_name, email, account_role)
values (
  '<ADMIN_USER_UUID>',
  'City Health Office Administrator',
  '<ADMIN_EMAIL>',
  'lgu_admin'
)
on conflict (user_id) do update
set full_name = excluded.full_name,
    email = excluded.email,
    account_role = 'lgu_admin',
    assigned_facility_id = null,
    account_status = 'active';
```

The check constraint requires an `lgu_admin` to have **no** assigned facility.

### Facility operator accounts

Create the auth user the same way, create or choose a facility in the dashboard,
then insert the profile:

```sql
insert into public.profiles
  (user_id, full_name, email, account_role, assigned_facility_id)
values (
  '<OPERATOR_USER_UUID>',
  '<OPERATOR_NAME>',
  '<OPERATOR_EMAIL>',
  'facility_operator',
  '<FACILITY_UUID>'
)
on conflict (user_id) do update
set full_name = excluded.full_name,
    email = excluded.email,
    account_role = 'facility_operator',
    assigned_facility_id = excluded.assigned_facility_id,
    account_status = 'active';
```

Operators are scoped to that one facility and cannot approve or publish.

---

## 4. Build the LGU dashboard (web)

The URL and key are **compile-time** values. A runtime environment variable or
`.env` file will not work.

```powershell
flutter build web --no-wasm-dry-run `
  --dart-define=SUPABASE_URL=https://<PROJECT_REF>.supabase.co `
  --dart-define=SUPABASE_ANON_KEY=<LEGACY_ANON_KEY> `
  --dart-define=MAPBOX_TOKEN=<MAPBOX_PUBLIC_TOKEN>
```

Serve `build/web` over HTTPS. For local development:

```powershell
flutter run -d chrome `
  --dart-define=SUPABASE_URL=https://<PROJECT_REF>.supabase.co `
  --dart-define=SUPABASE_ANON_KEY=<LEGACY_ANON_KEY>
```

Log in with the administrator account from step 3.

The web build is the **LGU console**, not the citizen app. Host it on an
LGU-only hostname such as `admin.yourlgu.gov.ph`.

---

## 5. Build the citizen app (Android/iOS)

Use the same Supabase defines. The citizen app reads only the public views.

```powershell
flutter build apk --release `
  --dart-define=SUPABASE_URL=https://<PROJECT_REF>.supabase.co `
  --dart-define=SUPABASE_ANON_KEY=<LEGACY_ANON_KEY> `
  --dart-define=MAPBOX_TOKEN=<MAPBOX_PUBLIC_TOKEN>
```

Local run:

```powershell
flutter run -d <DEVICE_ID> `
  --dart-define=SUPABASE_URL=https://<PROJECT_REF>.supabase.co `
  --dart-define=SUPABASE_ANON_KEY=<LEGACY_ANON_KEY>
```

Without both Supabase defines the app stays in **sample mode** and labels it as
sample data. That is intentional, not a failure.

The release APK currently uses the debug signing key. Before distributing,
configure a real keystore and a unique application ID (`android/app/build.gradle.kts`).

---

## 6. DeepSearch Edge Function

DeepSearch is optional. Without it, the LGU console shows “DeepSearch is not
configured on the server” and no records are invented.

### 6.1 Provider keys

You need two providers:

| Purpose | Provider | Key |
|---|---|---|
| Web search | Tavily **or** Brave | `tvly-...` or a Brave subscription token |
| Structured extraction | OpenAI, DeepSeek, or any OpenAI-compatible provider | `sk-...` |

Tavily is the simplest search choice. The extractor is pluggable:

- `DEEPSEARCH_EXTRACT_PROVIDER=openai`
- `DEEPSEARCH_EXTRACT_PROVIDER=deepseek`
- `DEEPSEARCH_EXTRACT_PROVIDER=openai-compatible` for OpenRouter, Groq, Mistral,
  Gemini’s OpenAI-compatible endpoint, and similar

Set `DEEPSEARCH_EXTRACT_BASE_URL` and `DEEPSEARCH_MODEL` for the chosen provider.
`DEEPSEARCH_MAX_RESULTS` (1–10, default 5) and
`DEEPSEARCH_MAX_SOURCE_CHARS` (1000–12000, default 4000) cap the prompt size and
therefore the per-search cost.

### 6.2 Set secrets

DeepSearch keys are **server-side only**. Never put them in a Flutter
`--dart-define` or in the repo.

DeepSeek example (lowest paid cost):

```powershell
npx supabase secrets set --project-ref <PROJECT_REF> `
  DEEPSEARCH_SEARCH_PROVIDER=tavily `
  DEEPSEARCH_SEARCH_API_KEY=<TAVILY_OR_BRAVE_KEY> `
  DEEPSEARCH_EXTRACT_PROVIDER=deepseek `
  DEEPSEARCH_EXTRACT_API_KEY=<DEEPSEEK_KEY> `
  DEEPSEARCH_EXTRACT_BASE_URL=https://api.deepseek.com/v1 `
  DEEPSEARCH_MODEL=deepseek-chat `
  DEEPSEARCH_MAX_RESULTS=5 `
  DEEPSEARCH_MAX_SOURCE_CHARS=4000 `
  DEEPSEARCH_MAX_OUTPUT_TOKENS=8192
```

OpenAI example:

```powershell
npx supabase secrets set --project-ref <PROJECT_REF> `
  DEEPSEARCH_EXTRACT_PROVIDER=openai `
  DEEPSEARCH_EXTRACT_API_KEY=<OPENAI_KEY> `
  DEEPSEARCH_MODEL=gpt-4.1-mini
```

Gemini example (OpenAI-compatible endpoint):

```powershell
npx supabase secrets set --project-ref <PROJECT_REF> `
  DEEPSEARCH_EXTRACT_PROVIDER=openai-compatible `
  DEEPSEARCH_EXTRACT_API_KEY=<GOOGLE_AI_STUDIO_KEY> `
  DEEPSEARCH_EXTRACT_BASE_URL=https://generativelanguage.googleapis.com/v1beta/openai `
  DEEPSEARCH_MODEL=gemini-2.5-flash
```

OpenCode Go example (OpenAI-compatible, counts against the Go allowance):

```powershell
npx supabase secrets set --project-ref <PROJECT_REF> `
  DEEPSEARCH_EXTRACT_PROVIDER=openai-compatible `
  DEEPSEARCH_EXTRACT_API_KEY=oc_sk_... `
  DEEPSEARCH_EXTRACT_BASE_URL=https://opencode.ai/inference/go/openai/v1 `
  DEEPSEARCH_MODEL=deepseek-v4.1-flash `
  DEEPSEARCH_MAX_OUTPUT_TOKENS=8192
```

Go is intended for coding-agent traffic; use it within the plan’s terms.

`SUPABASE_URL` and `SUPABASE_ANON_KEY` are injected automatically into Edge
Functions. Do not set them yourself.

### 6.3 Deploy

Docker is not required. `--use-api` bundles the function server-side:

```powershell
npx supabase functions deploy deepsearch `
  --project-ref <PROJECT_REF> `
  --use-api
```

The function:

- verifies the caller's Supabase session against `/auth/v1/user`
- searches the web
- asks OpenAI for structured candidate records
- returns candidates only; it never writes, approves, or publishes

The console saves returned candidates as `discovered` + `unpublished`, and an
officer reviews them. The location field is editable in the console; the default
is Cabadbaran City.

> Hardening note: the function verifies a valid session but does not check that
> the user is an `lgu_admin`. With public sign-ups disabled and only LGU users
> existing, that is acceptable. If you later allow other authenticated users,
> add a profile/role check before spending provider credits.

---

## 7. Mapbox (map and routes)

The map and the road-route service use a Mapbox **public** token (`pk...`).
Without a valid token the app keeps its illustrated map and straight-line route
fallback; it does not crash.

1. Create a Mapbox account and a public token.
2. Restrict it to your web domain and mobile bundle IDs.
3. Pass it with `--dart-define=MAPBOX_TOKEN=pk...`.
4. Replace the hardcoded fallback token in
   `lib/emergenc/widgets/ec_mapbox.dart` and the `MBXAccessToken` value in
   `ios/Runner/Info.plist` so a build without the define does not use the old
   token.

For native builds, Mapbox also downloads its SDK from a private Maven/CocoaPods
source. If a clean Android build fails resolving `com.mapbox.maps`, add a
**secret** Mapbox token as `MAPBOX_DOWNLOADS_TOKEN` in
`%USERPROFILE%\.gradle\gradle.properties` (Android) or `~/.netrc` (iOS). This is
a build-machine secret, not an app value.

---

## 8. Approved offline videos

The video catalogue is empty until you supply approved files and metadata. The
app will honestly say “No approved offline video published yet”.

For each approved video:

1. Upload the file to Storage → `media`.
2. Copy its public URL, e.g.
   `https://<PROJECT_REF>.supabase.co/storage/v1/object/public/media/cpr-adult.mp4`.
3. Compute the SHA-256. The database requires **lowercase** 64 hex characters:

```powershell
(Get-FileHash .\cpr-adult.mp4 -Algorithm SHA256).Hash.ToLower()
```

4. Insert the row in the SQL editor:

```sql
insert into public.media_resources (
  title, emergency_category, description, media_type,
  original_source, licensing_permission, file_location,
  duration, duration_seconds, language,
  review_status, reviewer, reviewed_at,
  content_version, source_url, sha256, offline_allowed
) values (
  'CPR for adults',
  'cpr',
  'Adult compression and rescue-breath demonstration.',
  'video',
  'Philippine Red Cross',
  'Written permission for offline distribution, 2026-11-30',
  'https://<PROJECT_REF>.supabase.co/storage/v1/object/public/media/cpr-adult.mp4',
  '4:12',
  252,
  'en',
  'approved',
  '<ADMIN_USER_UUID>',
  now(),
  '1.0',
  'https://original-source.example/cpr',
  '<LOWERCASE_SHA256>',
  true
);
```

Notes:

- `reviewer` must reference an existing `profiles.user_id` (the admin).
- `review_status = 'approved'` requires `reviewer` and `reviewed_at`.
- `offline_allowed = true` requires a non-empty `licensing_permission`, a
  `file_location`, and a `sha256`.
- `file_location` must be the **full public URL**, not a bucket path.
- `original_source` must be non-empty; the app shows it as the organization.
- `source_url` must be an `https://` URL or the app filters the row out.
- `media_type` must be `video` for the current player. Illustrations and
  diagrams are stored but not listed yet.
- Use `emergency_category` values from the schema (`cpr`, `choking`,
  `severe_bleeding`, etc.).

The app caches the catalogue, so reload SOS after inserting.

---

## 9. Docker

You do **not** need Docker for:

- hosted Supabase
- `supabase db push`
- `supabase functions deploy --use-api`
- the repo's SQL test suite (`tools/pg/run-tests.ps1`, native PostgreSQL 18)

You **do** need Docker Desktop if you want:

- `npx supabase start` (local Auth, Storage, Studio, Edge runtime)
- `npx supabase functions serve` (local function debugging)
- `npx supabase db reset` against the local stack

The local SQL suite expects PostgreSQL 18 at
`C:\Program Files\PostgreSQL\18\bin`. If you use a different install, edit
`tools/pg/local.ps1` and `tools/pg/run-tests.ps1`.

---

## 10. Verification

After setup:

```sql
-- should return the tables/views
select table_schema, table_name
from information_schema.tables
where table_schema in ('public', 'private')
order by 1, 2;

-- should return 3
select count(*) from public.profiles where account_role = 'lgu_admin';

-- should be readable with the anon key
select count(*) from public.public_facilities;
```

Then:

1. Open the web build, sign in as the admin.
2. Create a facility, add a source, submit it for review, approve it, publish it.
3. Open the citizen app; the facility should appear.
4. Turn off the network; the last published catalogue should still be visible
   and labelled as cached.
5. Open SOS; 911 should open the dialer and the ten guidance categories should
   be present.
6. In the LGU console, run DeepSearch. A configured function returns candidates;
   an unconfigured one shows the “not configured” message.

---

## 11. What to send me (and what not to)

Safe to send:

- Project URL (`https://<ref>.supabase.co`)
- Legacy anon key
- Project ref
- The admin account email (not the password)
- Which search provider you chose
- Any error output from the commands above

**Do not send:**

- `service_role` or `sb_secret_...` key
- Database password
- OpenAI / Tavily / Brave keys
- Mapbox secret (`sk...`) token
- Admin passwords

Set the secrets yourself with `supabase secrets set`. I can verify public reads
with the URL + anon key, and I can review the app build output without needing
any secret.
