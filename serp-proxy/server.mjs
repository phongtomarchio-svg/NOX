/**
 * Proxy minimale SerpApi → app Flutter (evita CORS su web).
 * Avvio: SERPAPI_KEY=xxx node server.mjs
 *        oppure crea .env con SERPAPI_KEY=...
 */
import http from 'node:http';
import { readFileSync, existsSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { dirname, join } from 'node:path';

const __dir = dirname(fileURLToPath(import.meta.url));
const PORT = Number(process.env.PORT ?? 3001);

function loadEnv() {
  const path = join(__dir, '.env');
  if (!existsSync(path)) return;
  for (const line of readFileSync(path, 'utf8').split('\n')) {
    const m = line.match(/^([A-Z_]+)=(.*)$/);
    if (m && !process.env[m[1]]) process.env[m[1]] = m[2].trim();
  }
}

loadEnv();
const API_KEY = process.env.SERPAPI_KEY ?? '';

function isDiscoteca(text = '') {
  const t = text.toLowerCase();
  return /(discoteca|disco|club|dj|techno|house|party|serata|night|after)/.test(t);
}

function mapEvent(raw, city) {
  const venue = raw.venue?.name ?? '';
  const addr = Array.isArray(raw.address) ? raw.address.join(', ') : (raw.address ?? '');
  const when = raw.date?.when ?? '';
  const title = raw.title ?? 'Evento';
  const id = `serp_${city}_${title.slice(0, 40)}_${raw.date?.start_date ?? ''}`.replace(/[^a-zA-Z0-9_]/g, '_');

  return {
    id,
    title,
    venue_name: venue || title,
    venueName: venue || title,
    address: addr,
    city,
    category: 'serata',
    event_type: 'PARTY',
    eventType: 'PARTY',
    image_url: raw.thumbnail ?? raw.image ?? null,
    imageUrl: raw.thumbnail ?? raw.image ?? null,
    date_text: when,
    link: raw.link ?? null,
    source: 'serpapi',
    pr_confirmed: false,
    prConfirmed: false,
    night_score: 55,
    nightScore: 55,
    verified: false,
  };
}

async function fetchEvents(city, query = 'discoteca') {
  if (!API_KEY) throw new Error('SERPAPI_KEY mancante nel .env del proxy');

  const params = new URLSearchParams({
    engine: 'google_events',
    q: `${query} ${city} stasera`,
    hl: 'it',
    gl: 'it',
    api_key: API_KEY,
  });

  const res = await fetch(`https://serpapi.com/search.json?${params}`);
  if (!res.ok) throw new Error(`SerpApi HTTP ${res.status}`);
  const data = await res.json();

  return (data.events_results ?? []).map((e) => mapEvent(e, city));
}

const server = http.createServer(async (req, res) => {
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'GET, OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type');

  if (req.method === 'OPTIONS') {
    res.writeHead(204);
    res.end();
    return;
  }

  const url = new URL(req.url ?? '/', `http://localhost:${PORT}`);

  if (url.pathname === '/health') {
    res.writeHead(200, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({ ok: true, hasKey: Boolean(API_KEY) }));
    return;
  }

  if (url.pathname !== '/discover') {
    res.writeHead(404, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({ message: 'Usa GET /discover?city=Catania' }));
    return;
  }

  const city = url.searchParams.get('city')?.trim();
  if (!city) {
    res.writeHead(400, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({ message: 'Parametro city obbligatorio' }));
    return;
  }
  const query = url.searchParams.get('q')?.trim() || 'discoteca';

  try {
    const events = await fetchEvents(city, query);
    res.writeHead(200, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({ city, query, count: events.length, events }));
  } catch (err) {
    res.writeHead(502, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({ message: err.message ?? 'Errore SerpApi' }));
  }
});

server.listen(PORT, () => {
  console.log(`Serp proxy → http://localhost:${PORT}/discover?city=Catania`);
  if (!API_KEY) console.warn('⚠️  SERPAPI_KEY mancante: crea serp-proxy/.env');
});
