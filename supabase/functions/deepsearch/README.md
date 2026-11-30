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
  DEEPSEARCH_EXTRACT_PROVIDER=deepseek `
  DEEPSEARCH_EXTRACT_API_KEY=... `
  DEEPSEARCH_EXTRACT_BASE_URL=https://api.deepseek.com/v1 `
  DEEPSEARCH_MODEL=deepseek-chat `
  DEEPSEARCH_MAX_RESULTS=5 `
  DEEPSEARCH_MAX_SOURCE_CHARS=4000 `
  DEEPSEARCH_MAX_OUTPUT_TOKENS=8192
```

Providers supported:

- Search: `tavily` or `brave`
- Extraction: `openai`, `deepseek`, or `openai-compatible`

`openai-compatible` covers OpenRouter, Groq, Mistral, Gemini’s OpenAI-compatible
endpoint, and any other provider exposing `/chat/completions` and JSON mode.
Set `DEEPSEARCH_EXTRACT_BASE_URL` to the provider’s `/v1` URL.

`DEEPSEARCH_MAX_RESULTS` (1–10, default 5) and
`DEEPSEARCH_MAX_SOURCE_CHARS` (1000–12000, default 4000) bound the prompt size
and therefore the per-search cost. `DEEPSEARCH_MAX_OUTPUT_TOKENS` (1024–16384,
default 8192) leaves enough room for reasoning models that count reasoning
tokens against the output budget.

Without both keys the function returns HTTP 503 and the console shows “not
configured” rather than inventing results.

### DeepSeek example

```powershell
npx supabase secrets set `
  DEEPSEARCH_SEARCH_PROVIDER=tavily `
  DEEPSEARCH_SEARCH_API_KEY=... `
  DEEPSEARCH_EXTRACT_PROVIDER=deepseek `
  DEEPSEARCH_EXTRACT_API_KEY=sk-... `
  DEEPSEARCH_EXTRACT_BASE_URL=https://api.deepseek.com/v1 `
  DEEPSEARCH_MODEL=deepseek-chat
```

### Gemini example (OpenAI-compatible endpoint)

```powershell
npx supabase secrets set `
  DEEPSEARCH_EXTRACT_PROVIDER=openai-compatible `
  DEEPSEARCH_EXTRACT_API_KEY=<GOOGLE_AI_STUDIO_KEY> `
  DEEPSEARCH_EXTRACT_BASE_URL=https://generativelanguage.googleapis.com/v1beta/openai `
  DEEPSEARCH_MODEL=gemini-2.5-flash
```

### OpenCode Go example

Go is an OpenAI-compatible endpoint. It sends `x-opencode-session` and a
`User-Agent`, and its usage counts against the Go plan's allowance.

```powershell
npx supabase secrets set `
  DEEPSEARCH_EXTRACT_PROVIDER=openai-compatible `
  DEEPSEARCH_EXTRACT_API_KEY=oc_sk_... `
  DEEPSEARCH_EXTRACT_BASE_URL=https://opencode.ai/inference/go/openai/v1 `
  DEEPSEARCH_MODEL=deepseek-v4.1-flash `
  DEEPSEARCH_MAX_OUTPUT_TOKENS=8192
```

Go is intended for coding-agent traffic. Use it within the plan's terms; it is
not an unlimited free extraction service.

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
