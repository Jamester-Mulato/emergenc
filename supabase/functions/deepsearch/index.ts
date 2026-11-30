// EmergenC DeepSearch Edge Function.
//
// It only discovers and extracts candidate artifacts. It never writes to the
// database, never approves, and never publishes. The LGU console saves the
// returned artifacts as unpublished records and an officer reviews them.
//
// Required secrets:
//   SUPABASE_URL, SUPABASE_ANON_KEY
//   DEEPSEARCH_SEARCH_PROVIDER=tavily|brave
//   DEEPSEARCH_SEARCH_API_KEY
//   DEEPSEARCH_EXTRACT_PROVIDER=openai
//   DEEPSEARCH_EXTRACT_API_KEY
//   DEEPSEARCH_MODEL=gpt-4.1-mini   (optional)
//
// Deploy: npx supabase functions deploy deepsearch

const cors = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
  'Access-Control-Allow-Methods': 'POST, OPTIONS',
};

type SearchHit = {
  title: string;
  url: string;
  content: string;
  published?: string;
};

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') return new Response('ok', { headers: cors });
  if (req.method !== 'POST') return json({ error: 'Method not allowed' }, 405);

  const supabaseUrl = Deno.env.get('SUPABASE_URL') ?? '';
  const anonKey = Deno.env.get('SUPABASE_ANON_KEY') ?? '';
  const bearer = req.headers.get('Authorization')?.replace(/^Bearer\s+/i, '') ?? '';
  if (!supabaseUrl || !anonKey || !bearer) {
    return json({ error: 'Missing Supabase session.' }, 401);
  }

  const userResponse = await fetch(`${supabaseUrl}/auth/v1/user`, {
    headers: { apikey: anonKey, Authorization: `Bearer ${bearer}` },
  });
  if (!userResponse.ok) return json({ error: 'Invalid session.' }, 401);

  let body: { type?: string; query?: string; location?: string };
  try {
    body = await req.json();
  } catch {
    return json({ error: 'Invalid JSON body.' }, 400);
  }
  const type = body.type === 'assistance' ? 'assistance' : 'facility';
  const query = (body.query ?? '').trim();
  const location = (body.location ?? 'Cabadbaran City, Agusan del Norte').trim();
  if (!query) return json({ error: 'A search query is required.' }, 400);

  const searchProvider = (Deno.env.get('DEEPSEARCH_SEARCH_PROVIDER') ?? '').toLowerCase();
  const searchKey = Deno.env.get('DEEPSEARCH_SEARCH_API_KEY') ?? '';
  const extractProvider = (Deno.env.get('DEEPSEARCH_EXTRACT_PROVIDER') ?? '').toLowerCase();
  const extractKey = Deno.env.get('DEEPSEARCH_EXTRACT_API_KEY') ?? '';
  if (!searchProvider || !searchKey || !extractProvider || !extractKey) {
    return json({
      error: 'DeepSearch is not configured on the server.',
      detail: 'Set DEEPSEARCH_SEARCH_PROVIDER, DEEPSEARCH_SEARCH_API_KEY, '
        + 'DEEPSEARCH_EXTRACT_PROVIDER and DEEPSEARCH_EXTRACT_API_KEY.',
    }, 503);
  }

  let hits: SearchHit[];
  try {
    hits = await search(searchProvider, searchKey, `${query} ${location}`);
  } catch (error) {
    return json({ error: `Search failed: ${error}` }, 502);
  }
  if (hits.length === 0) {
    return json({ artifacts: [], searchStatus: 'partial' }, 200);
  }

  let extraction: { artifacts?: unknown[]; errors?: string[] };
  try {
    extraction = await extract(extractProvider, extractKey, type, query, location, hits);
  } catch (error) {
    return json({ error: `Extraction failed: ${error}` }, 502);
  }

  const artifacts = Array.isArray(extraction.artifacts)
    ? extraction.artifacts.filter(isArtifact).map((artifact) => normalize(artifact, type))
    : [];
  return json({
    artifacts,
    searchStatus: artifacts.length === 0 ? 'partial' : 'completed',
    errors: extraction.errors ?? [],
  }, 200);
});

async function search(provider: string, key: string, query: string): Promise<SearchHit[]> {
  if (provider === 'tavily') {
    const response = await fetch('https://api.tavily.com/search', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        api_key: key,
        query,
        search_depth: 'advanced',
        include_raw_content: true,
        max_results: 8,
      }),
    });
    if (!response.ok) throw new Error(`Tavily ${response.status}`);
    const data = await response.json();
    return (data.results ?? []).map((item: Record<string, unknown>) => ({
      title: `${item.title ?? ''}`,
      url: `${item.url ?? ''}`,
      content: `${item.raw_content ?? item.content ?? ''}`.slice(0, 12000),
      published: item.published_date ? `${item.published_date}` : undefined,
    }));
  }
  if (provider === 'brave') {
    const url = new URL('https://api.search.brave.com/res/v1/web/search');
    url.searchParams.set('q', query);
    url.searchParams.set('count', '8');
    const response = await fetch(url, {
      headers: { 'X-Subscription-Token': key, Accept: 'application/json' },
    });
    if (!response.ok) throw new Error(`Brave ${response.status}`);
    const data = await response.json();
    return (data.web?.results ?? []).map((item: Record<string, unknown>) => ({
      title: `${item.title ?? ''}`,
      url: `${item.url ?? ''}`,
      content: `${item.description ?? ''}`,
      published: item.age ? undefined : undefined,
    }));
  }
  throw new Error(`Unsupported search provider: ${provider}`);
}

async function extract(
  provider: string,
  key: string,
  type: string,
  query: string,
  location: string,
  hits: SearchHit[],
): Promise<{ artifacts?: unknown[]; errors?: string[] }> {
  if (provider !== 'openai') throw new Error(`Unsupported extractor: ${provider}`);
  const model = Deno.env.get('DEEPSEARCH_MODEL') ?? 'gpt-4.1-mini';
  const schema = type === 'assistance'
    ? {
      programName: 'string', issuingAgency: 'string', assistanceCategory: 'string',
      description: 'string', eligibleBeneficiaries: 'string',
      eligibilityConditions: 'string', requiredDocuments: ['string'],
      applicationProcedure: 'string', benefitCoverage: 'string',
      benefitAmount: 'string or null', geographicCoverage: 'string',
      applicationDeadline: 'YYYY-MM-DD or null', officialContact: 'string',
      publicationDate: 'YYYY-MM-DD or null',
    }
    : {
      officialName: 'string', commonName: 'string', facilityType: 'string',
      ownership: 'string', address: 'string', latitude: 'number or null',
      longitude: 'number or null', entranceLatitude: 'number or null',
      entranceLongitude: 'number or null', entranceAccessNote: 'string',
      hoursSummary: 'string', mainContactNumber: 'string',
      facilityDescription: 'string', availableServices: [
        { name: 'string', availability: 'available|limited|unavailable|unknown', note: 'string' },
      ], emergencyAvailability: 'string',
    };

  const prompt = `You extract ${type} records for Cabadbaran City from search results.
Rules:
- Use only facts present in the supplied sources. Never invent amounts, deadlines,
  contacts, coordinates, eligibility, or services.
- Omit a field or use null when the sources do not state it.
- Every artifact must list the exact source URLs used.
- Report conflicting values and missing fields.
- Do not approve, publish, or claim the record is operational.

Return JSON: {"artifacts":[{"kind":"${type}","fields":${JSON.stringify(schema)},
"sources":[{"title","url","organization","sourceType","publicationDate",
"retrievalDate","reliabilityNotes"}],"missingFields":["..."],
"conflicts":[{"field","values","sourceUrls"}],"duplicateCandidateIds":[],
"retrievalDate":"${new Date().toISOString().slice(0, 10)}"}],"errors":[]}

Search query: ${query}
Location: ${location}
Sources:
${hits.map((hit, index) => `[${index + 1}] ${hit.title}\nURL: ${hit.url}\n${hit.content}`).join('\n\n')}`;

  const response = await fetch('https://api.openai.com/v1/chat/completions', {
    method: 'POST',
    headers: {
      Authorization: `Bearer ${key}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({
      model,
      temperature: 0,
      response_format: { type: 'json_object' },
      messages: [
        { role: 'system', content: 'You are a careful public-information extraction assistant. Never fabricate.' },
        { role: 'user', content: prompt },
      ],
    }),
  });
  if (!response.ok) throw new Error(`OpenAI ${response.status}`);
  const data = await response.json();
  const text = data.choices?.[0]?.message?.content ?? '{}';
  return JSON.parse(text);
}

function isArtifact(value: unknown): value is Record<string, unknown> {
  return typeof value === 'object' && value !== null
    && typeof (value as Record<string, unknown>).fields === 'object';
}

function normalize(artifact: Record<string, unknown>, type: string) {
  const sources = Array.isArray(artifact.sources) ? artifact.sources : [];
  return {
    kind: type,
    fields: artifact.fields ?? {},
    sources: sources
      .filter((source): source is Record<string, unknown> =>
        typeof source === 'object' && source !== null
        && typeof (source as Record<string, unknown>).url === 'string')
      .map((source) => ({
        title: `${source.title ?? 'Untitled source'}`,
        url: `${source.url}`,
        organization: `${source.organization ?? ''}`,
        sourceType: `${source.sourceType ?? 'other'}`,
        publicationDate: source.publicationDate ?? null,
        retrievalDate: `${source.retrievalDate ?? new Date().toISOString().slice(0, 10)}`,
        reliabilityNotes: `${source.reliabilityNotes ?? ''}`,
      })),
    missingFields: Array.isArray(artifact.missingFields)
      ? artifact.missingFields.map(String)
      : [],
    conflicts: Array.isArray(artifact.conflicts) ? artifact.conflicts : [],
    duplicateCandidateIds: Array.isArray(artifact.duplicateCandidateIds)
      ? artifact.duplicateCandidateIds.map(String)
      : [],
    retrievalDate: `${artifact.retrievalDate ?? new Date().toISOString().slice(0, 10)}`,
    fixtureKey: '',
  };
}

function json(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...cors, 'Content-Type': 'application/json' },
  });
}
