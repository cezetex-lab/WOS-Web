// Guard: call every RPC used by the frontend and verify expected output keys.
// Usage: node scripts/verify-rpc-keys.mjs
// Requires .env.local with VITE_SUPABASE_URL, VITE_SUPABASE_ANON_KEY,
// and optional TEST_ADMIN_EMAIL/TEST_ADMIN_PASSWORD, TEST_WORKER_EMAIL/TEST_WORKER_PASSWORD.
import { createClient } from '@supabase/supabase-js';
import { readFileSync, readdirSync, statSync } from 'node:fs';
import { join } from 'node:path';

function loadEnv(file) {
  const out = {};
  try {
    for (const line of readFileSync(file, 'utf8').split(/\r?\n/)) {
      const m = line.match(/^\s*([A-Z0-9_]+)\s*=\s*(.*)\s*$/);
      if (m) out[m[1]] = m[2].replace(/^['"]|['"]$/g, '');
    }
  } catch {}
  return out;
}

const env = { ...loadEnv('.env.local'), ...process.env };
const url = env.VITE_SUPABASE_URL || env.SUPABASE_URL;
const anon = env.VITE_SUPABASE_ANON_KEY || env.SUPABASE_ANON_KEY;
if (!url || !anon) {
  console.error('Missing VITE_SUPABASE_URL / VITE_SUPABASE_ANON_KEY');
  process.exit(1);
}

// Scan src/ for rpc calls
function walk(dir, acc = []) {
  for (const f of readdirSync(dir)) {
    const p = join(dir, f);
    const s = statSync(p);
    if (s.isDirectory()) walk(p, acc);
    else if (/\.(ts|tsx)$/.test(f)) acc.push(p);
  }
  return acc;
}
const rpcRe = /\.rpc\(\s*['"]([a-zA-Z0-9_]+)['"]/g;
const rpcs = new Set();
for (const f of walk('src')) {
  const txt = readFileSync(f, 'utf8');
  let m;
  while ((m = rpcRe.exec(txt)) !== null) rpcs.add(m[1]);
}
const sorted = [...rpcs].sort();
console.log(`Found ${sorted.length} unique RPCs in src/`);

// Load expected keys config
let expected = {};
try {
  expected = JSON.parse(readFileSync('scripts/rpc-expected-keys.json', 'utf8'));
} catch {}

const SCHEMA_ERROR_CODES = new Set(['42883', '42703', '42P01', '42601', '42704']);
const AUTH_ERROR_CODES = new Set(['42501', 'PGRST301']);

async function login(email, password) {
  if (!email || !password) return null;
  const c = createClient(url, anon);
  const { data, error } = await c.auth.signInWithPassword({ email, password });
  if (error) { console.warn('Login failed:', email, error.message); return null; }
  return c;
}

// Existence check via pg_proc (DATABASE_URL)
try {
  const { Client } = await import('pg');
  const c = new Client({ connectionString: env.DATABASE_URL });
  await c.connect();
  const res = await c.query(`SELECT proname FROM pg_proc WHERE pronamespace=(SELECT oid FROM pg_namespace WHERE nspname='public')`);
  const existing = new Set(res.rows.map((r) => r.proname));
  const missing = sorted.filter((n) => !existing.has(n));
  if (missing.length) {
    console.error('MISSING FUNCTIONS:', missing.join(', '));
    failures += missing.length;
  } else {
    console.log('All RPCs exist in pg_proc.');
  }
  await c.end();
} catch (e) {
  console.warn('Existence check skipped:', e.message);
}

const adminClient = await login(env.TEST_ADMIN_EMAIL, env.TEST_ADMIN_PASS);
// Worker session requires custom login; skip unless TEST_WORKER_EMAIL/PASS provided.
const workerClient = await login(env.TEST_WORKER_EMAIL, env.TEST_WORKER_PASS);

let failures = 0;
for (const name of sorted) {
  // Try admin then worker
  const clients = [adminClient, workerClient].filter(Boolean);
  if (clients.length === 0) {
    console.warn(`SKIP ${name}: no test credentials`);
    continue;
  }
  let ok = false;
  let lastErr = null;
  const cfg = expected[name] || {};
  const params = cfg.params || {};
  const keys = cfg.keys || [];
  for (const c of clients) {
    const { data, error } = await c.rpc(name, params);
    if (error) {
      lastErr = error;
      if (SCHEMA_ERROR_CODES.has(error.code)) {
        console.error(`FAIL ${name}: ${error.code} ${error.message}`);
        failures++;
        ok = true;
        break;
      }
      // PGRST202 without params = requires params, not drift -> skip calling
      if (error.code === 'PGRST202') {
        console.log(`SKIP ${name}: requires params (not provided)`);
        ok = true;
        break;
      }
      continue;
    }
    ok = true;
    if (keys.length) {
      let sample = data;
      if (sample && sample.ok === false) { console.log(`OK ${name} (access denied, skip keys)`); ok = true; break; }
      if (sample && sample.ok === true && Array.isArray(sample.data)) sample = sample.data;
      if (Array.isArray(sample)) {
        if (sample.length === 0) { console.log(`OK ${name} (empty result, skip keys)`); }
        else {
          const missing = keys.filter((k) => !(k in (sample[0] || {})));
          if (missing.length) { console.error(`KEYFAIL ${name}: missing ${missing.join(',')}`); failures++; }
          else { console.log(`OK ${name} (keys present)`); }
        }
      } else if (sample && typeof sample === 'object') {
        const missing = keys.filter((k) => !(k in sample));
        if (missing.length) { console.error(`KEYFAIL ${name}: missing ${missing.join(',')}`); failures++; }
        else { console.log(`OK ${name} (keys present)`); }
      } else {
        console.log(`OK ${name} (no object result, skip keys)`);
      }
    } else {
      console.log(`OK ${name}`);
    }
    break;
  }
  if (!ok && lastErr) {
    // only auth errors -> acceptable
    if (AUTH_ERROR_CODES.has(lastErr.code)) {
      console.log(`AUTH ${name} (${lastErr.code}) - skipped (permission)`);
    } else {
      console.error(`FAIL ${name}: ${lastErr.code} ${lastErr.message}`);
      failures++;
    }
  }
}

console.log(`\nDone. failures=${failures}`);
process.exit(failures > 0 ? 1 : 0);