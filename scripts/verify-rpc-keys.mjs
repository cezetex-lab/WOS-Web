// Guard: call every RPC used by the frontend and verify expected output keys.
// Usage: node scripts/verify-rpc-keys.mjs
// Requires .env.local with VITE_SUPABASE_URL, VITE_SUPABASE_ANON_KEY,
// DATABASE_URL, and TEST_ADMIN_EMAIL/TEST_ADMIN_PASS.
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

function walk(dir, acc = []) {
  for (const f of readdirSync(dir)) {
    const p = join(dir, f);
    const s = statSync(p);
    if (s.isDirectory()) walk(p, acc);
    else if (/\.(ts|tsx)$/.test(f)) acc.push(p);
  }
  return acc;
}
const rpcRe = /\brpc\(\s*['"]([a-zA-Z0-9_]+)['"]/g;
const rpcs = new Set();
for (const f of walk('src')) {
  const txt = readFileSync(f, 'utf8');
  let m;
  while ((m = rpcRe.exec(txt)) !== null) rpcs.add(m[1]);
}
let sorted = [...rpcs].sort();
// Also exercise worker-scoped RPCs even if not referenced in src/, so schema
// drift on those is caught by this guard.
const workerScopedExtras = [
  // Batch 10 (migrasi 366) menghapus get_worker_capability/career/exit/notifications/relations/skills
  // karena dead code; nama itu dikeluarkan dari daftar ini supaya tidak dilaporkan MISSING.
  'get_worker_activities','get_worker_attendance','get_worker_badges','get_worker_benefits',
  'get_worker_certifications','get_worker_engagement',
  'get_worker_kpi','get_worker_learning','get_worker_leave','get_worker_medical',
  'get_worker_narrative','get_worker_overtime','get_worker_payroll',
  'get_worker_payroll_secure','get_worker_profile','get_worker_referrals',
  'get_worker_requests','get_worker_status','get_worker_tasks','submit_voice',
];
for (const r of workerScopedExtras) if (!sorted.includes(r)) sorted.push(r);
sorted.sort();
console.log(`Found ${sorted.length} unique RPCs in src/ (incl. worker-scoped extras)`);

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

// Fetch param info for all RPCs from pg_proc
const { Client } = await import('pg');
const pgClient = new Client({ connectionString: env.DATABASE_URL });
await pgClient.connect();
const paramRes = await pgClient.query(
  `SELECT p.proname, p.proargnames, p.proargtypes::regtype[]::text[] AS argtypes
   FROM pg_proc p JOIN pg_namespace n ON n.oid=p.pronamespace
   WHERE n.nspname='public' AND p.proname = ANY($1::text[])`,
  [sorted]
);
// Group by name, pick overload with most params
const paramInfo = {};
for (const row of paramRes.rows) {
  const names = row.proargnames || [];
  const types = row.argtypes || [];
  const cur = paramInfo[row.proname];
  if (!cur || names.length > cur.names.length) {
    paramInfo[row.proname] = { names, types };
  }
}
// Existence check
const existRes = await pgClient.query(
  `SELECT proname FROM pg_proc p JOIN pg_namespace n ON n.oid=p.pronamespace WHERE n.nspname='public'`
);
const existing = new Set(existRes.rows.map((r) => r.proname));
const missing = sorted.filter((n) => !existing.has(n));
if (missing.length) {
  console.error('MISSING FUNCTIONS:', missing.join(', '));
} else {
  console.log('All RPCs exist in pg_proc.');
}
await pgClient.end();

function typeDefault(type, name, cfgParams) {
  if (cfgParams && Object.prototype.hasOwnProperty.call(cfgParams, name)) {
    return cfgParams[name];
  }
  const t = (type || '').toLowerCase();
  if (t.includes('int') || t.includes('numeric') || t.includes('decimal') || t.includes('float') || t.includes('double')) return 0;
  if (t.includes('bool')) return false;
  if (t.includes('json')) return {};
  if (t.includes('uuid')) return null;
  if (t.includes('date') || t.includes('timestamp')) return null;
  // text/varchar/other
  if (name === 'p_nrp') return 'NRP002';
  if (name === 'p_type') return 'leave';
  if (name === 'p_limit') return 50;
  if (name.toLowerCase().includes('priority')) return 'medium';
  if (name.toLowerCase().includes('status')) return 'Pending';
  if (name.toLowerCase().includes('events')) return [];
  if (name.toLowerCase().includes('array') || name.toLowerCase().includes('ids')) return [];
  return '';
}

const adminClient = await login(env.TEST_ADMIN_EMAIL, env.TEST_ADMIN_PASS);
// Pusat admin (has employee.view_all) for worker-scoped RPC key checks.
const pusatEmail = env.TEST_ADMIN_PUSAT_EMAIL || env.E2E_ADMIN_PUSAT_EMAIL || 'pusat@insightwos.com';
const pusatPass = env.TEST_ADMIN_PUSAT_PASS || env.E2E_ADMIN_PUSAT_PASS;
const pusatClient = await login(pusatEmail, pusatPass);
// Worker session via Supabase auth (email derived from NRP).
const workerEmail = env.TEST_WORKER_EMAIL || (env.TEST_WORKER_NRP ? `${env.TEST_WORKER_NRP.toLowerCase()}@insightwos.internal` : null);
const workerClient = await login(workerEmail, env.TEST_WORKER_PASS);

// Worker login smoke (anon) via login_worker / login_worker_by_email, so the
// guard distinguishes a broken worker login from RPC schema drift.
const anonClient = createClient(url, anon);
const nikLogin = await anonClient.rpc('login_worker', { p_nrp: env.TEST_WORKER_NRP, p_nik: env.TEST_WORKER_NIK, p_password: env.TEST_WORKER_PASS });
if (nikLogin.error || !nikLogin.data?.ok) {
  console.warn('WARN worker login (NRP+NIK):', nikLogin.error?.message || nikLogin.data?.msg);
} else {
  console.log('OK worker login (NRP+NIK):', nikLogin.data.nrp);
}
const emailLogin = await anonClient.rpc('login_worker_by_email', { p_email: workerEmail, p_password: env.TEST_WORKER_PASS });
if (emailLogin.error || !emailLogin.data?.ok) {
  console.warn('WARN worker login (by email):', emailLogin.error?.message || emailLogin.data?.msg);
} else {
  console.log('OK worker login (by email):', emailLogin.data.nrp);
}

let failures = missing.length;
for (const name of sorted) {
  const cfg = expected[name] || {};
  const cfgParams = cfg.params || {};
  const keys = cfg.keys || [];

  // Build params from pg_proc info
  const info = paramInfo[name];
  const params = {};
  if (info && info.names.length > 0) {
    for (let i = 0; i < info.names.length; i++) {
      const pname = info.names[i];
      if (!pname) continue;
      params[pname] = typeDefault(info.types[i], pname, cfgParams);
    }
  } else {
    // no named params; use config params only
    Object.assign(params, cfgParams);
  }
  // Merge any extra config params not in pg_proc
  for (const k of Object.keys(cfgParams)) {
    if (!Object.prototype.hasOwnProperty.call(params, k)) params[k] = cfgParams[k];
  }

  const clients = [adminClient, pusatClient, workerClient].filter(Boolean);
  if (clients.length === 0) {
    console.warn(`SKIP ${name}: no test credentials`);
    continue;
  }
  let ok = false;
  let lastErr = null;
  for (const c of clients) {
    // Worker client exercises its own row (self), so access-denied is not
    // confused with schema drift.
    const callParams = { ...params };
    if (c === workerClient && Object.prototype.hasOwnProperty.call(callParams, 'p_nrp')) {
      callParams.p_nrp = env.TEST_WORKER_NRP || callParams.p_nrp;
    }
    const { data, error } = await c.rpc(name, callParams);
    if (error) {
      lastErr = error;
      if (SCHEMA_ERROR_CODES.has(error.code)) {
        console.error(`FAIL ${name}: ${error.code} ${error.message}`);
        failures++;
        ok = true;
        break;
      }
      if (error.code === 'PGRST202') {
        console.log(`SKIP ${name}: no matching signature`);
        ok = true;
        break;
      }
      if (error.code && error.code.startsWith('23')) {
        console.log(`DATA ${name}: constraint ${error.code} (dummy params, not drift)`);
        ok = true;
        break;
      }
      continue;
    }
    ok = true;
    // Handle {ok:false} access denied -> try next client
    let sample = data;
    if (sample && sample.ok === false) {
      lastErr = { code: '42501', message: sample.msg || 'Akses ditolak.' };
      ok = false;
      continue;
    }
    if (sample && sample.ok === true && Array.isArray(sample.data)) sample = sample.data;
    if (keys.length) {
      if (Array.isArray(sample)) {
        if (sample.length === 0) {
          console.log(`OK ${name} (empty result, skip keys)`);
        } else {
          const missingKeys = keys.filter((k) => !(k in (sample[0] || {})));
          if (missingKeys.length) {
            console.error(`KEYFAIL ${name}: missing ${missingKeys.join(',')}`);
            failures++;
          } else {
            console.log(`OK ${name} (keys present)`);
          }
        }
      } else if (sample && typeof sample === 'object') {
        const missingKeys = keys.filter((k) => !(k in sample));
        if (missingKeys.length) {
          console.error(`KEYFAIL ${name}: missing ${missingKeys.join(',')}`);
          failures++;
        } else {
          console.log(`OK ${name} (keys present)`);
        }
      } else {
        console.log(`OK ${name} (no object result, skip keys)`);
      }
    } else {
      console.log(`OK ${name}`);
    }
    break;
  }
  if (!ok && lastErr) {
    if (AUTH_ERROR_CODES.has(lastErr.code)) {
      console.log(`ACCESS-DENIED ${name} (${lastErr.code}) - skipped (expected permission)`);
    } else {
      console.error(`FAIL ${name}: ${lastErr.code} ${lastErr.message}`);
      failures++;
    }
  }
}

console.log(`\nDone. failures=${failures}`);
process.exit(failures > 0 ? 1 : 0);