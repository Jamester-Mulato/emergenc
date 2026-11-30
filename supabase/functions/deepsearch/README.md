# DeepSearch Edge Function

`deepsearch/index.ts` discovers candidate facilities or assistance programmes and
extracts the fields it can support from the retrieved sources. It never writes to
the database, approves, or publishes. The LGU console saves results as
`discovered` + `unpublished` and an officer reviews them.

## Configure

```powershell
npx supabase secrets set `
  DEEPSEARCH_SEARCH_PROVIDER=tavily `
  DEEPSEARCH_SEARCH_API_KEY=... `
  DEEPSEARCH_EXTRACT_PROVIDER=openai `
  DEEPSEARCH_EXTRACT_API_KEY=... `
  DEEPSEARCH_MODEL=gpt-4.1-mini
```

Providers supported: `tavily` or `brave` for search, `openai` for structured
extraction. Without both keys the function returns HTTP 503 and the console shows
“not configured” rather than inventing results.

## Deploy

```powershell
npx supabase functions deploy deepsearch
```

The Flutter web console calls `/functions/v1/deepsearch` with the officer JWT. The
function verifies the session against Supabase Auth before searching.

## Guardrails

- The model prompt forbids inventing contacts, coordinates, amounts, deadlines,
  eligibility, or services.
- Missing fields are returned explicitly.
- Conflicts are returned explicitly.
- The response is candidate data only. It is not proof and not a publication.
