#!/usr/bin/env node
/**
 * verify-acl-dependencies.mjs — guard P1-POST-HARDENING-AUDIT (Tahap 1).
 *
 * KENAPA ADA
 *   `172_hardening_grants.sql` me-REVOKE seluruh fungsi lalu GRANT balik hanya
 *   daftar putih. Fungsi yang lahir/berubah setelah itu bisa berakhir tanpa
 *   `EXECUTE` untuk role pemanggilnya — dan **tidak ada satu pun gate** yang
 *   berteriak. Akibat nyata (audit 2026-10-18): 9 fungsi yang dipanggil
 *   `src/` mengembalikan `42501` di produksi berbulan-bulan tanpa terdeteksi.
 *   Guard yang diam = guard palsu (§0.19), jadi ketergantungan ACL dijadikan
 *   exit code.
 *
 * APA YANG DIPERIKSA (rujukan → role yang WAJIB bisa EXECUTE)
 *   1. `src/**` yang memanggil RPC        → `authenticated`
 *      (literal nama fungsi di berkas yang memakai `.rpc(`/`rpc(`/`useRpcQuery`)
 *   2. `PRE_AUTH_RPCS` (pra-login)        → `anon` + `authenticated`
 *      Daftar eksplisit + alasan; diverifikasi juga bahwa namanya benar-benar
 *      muncul di src/ (kalau tidak, guard MERAH → daftar basi).
 *   3. `supabase/functions/**`            → `service_role`
 *   4. Policy RLS (`pg_policies.qual`/`with_check`)
 *                                        → `authenticated`
 *      Kelas asli "46 grant yatim": policy tertulis, tapi evaluasinya 42501
 *      untuk SEMUA user (kasus `is_admin_or_owner`, ditutup migrasi 263).
 *   5. Overload: cukup SATU overload yang bisa dieksekusi (pemanggil memilih
 *      signature lewat argumen), kecuali overload itu memang satu-satunya.
 *   6. BODY→BODY (K4, 2026-12-12): fungsi `SECURITY INVOKER` yang bisa
 *      dieksekusi role R dan Di DALAM badannya memanggil fungsi lain, mewajibkan
 *      fungsi yang dipanggil itu juga bisa dieksekusi R. Tanpa aturan ini,
 *      `REVOKE`/`DROP` pada fungsi pembantu memutus pemanggilnya saat runtime
 *      (42501), dan tidak ada guard yang melihatnya — pemeriksaan "0 rujukan di
 *      badan fungsi lain" selama batch DROP dilakukan manual.
 *      Fungsi `SECURITY DEFINER` dilewati: badannya berjalan sebagai owner.
 *
 * BATAS BAWAH DETEKSI (K1, 2026-12-12)
 *   Kalau berkas pemanggil ada tetapi nol nama RPC terdeteksi, guard TIDAK
 *   boleh hijau: itu tanda pola deteksi rusak (bukan tanda repo bersih).
 *   Kondisi itu → exit 2 (TIDAK BISA MEMVERIFIKASI).
 *
 * TIDAK diperiksa (sengaja, dengan alasan)
 *   - Trigger: fungsi trigger dieksekusi oleh mesin dengan hak pemilik fungsi,
 *     bukan role pemanggil → `EXECUTE` role tidak relevan. Dilaporkan sebagai
 *     INFO saja.
 *   - Cron `cron.job`: berjalan sebagai pemilik job (postgres) yang sudah punya
 *     hak; dilaporkan INFO.
 *
 * EXIT CODE
 *   0 = bersih · 1 = ada pelanggaran · 2 = TIDAK BISA MEMVERIFIKASI
 *   (DATABASE_URL absen / koneksi gagal / katalog kosong / deteksi nol).
 *   Exit 2 disengaja: guard tidak boleh hijau palsu saat datanya tidak ada (§0.24).
 *
 * PEMAKAIAN
 *   npm run verify:acl-dependencies
 *   node scripts/verify-acl-dependencies.mjs --json        # ringkasan JSON saja
 *   node scripts/verify-acl-dependencies.mjs --catalog-json=<path>
 *     # jalankan aturan terhadap potret katalog (fixture/bukti MERAH) tanpa DB.
 *     # Bentuk: { "functions": [{oid,proname,prosecdef,prosrc,auth_exec,anon_exec,svc_exec}],
 *     #          "policies": [{tablename,policyname,qual,with_check}] }
 */
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import dotenv from 'dotenv';
import pg from 'pg';

dotenv.config({ path: '.env.local' });

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const argv = process.argv.slice(2);
const JSON_ONLY = argv.includes('--json');
const argVal = (name) => {
  const hit = argv.find((a) => a.startsWith(`--${name}=`));
  return hit ? hit.slice(name.length + 3) : null;
};
const CATALOG_PATH = argVal('catalog-json');

/**
 * RPC yang dipanggil SEBELUM sesi Supabase ada. Wajib bisa dieksekusi `anon`.
 * Setiap entri WAJIB punya alasan + bukti lokasi; guard memverifikasi nama ini
 * benar-benar muncul di src/ supaya daftar tidak membusuk.
 */
const PRE_AUTH_RPCS = [
  {
    name: 'check_registration_status',
    reason: 'Home.tsx memanggilnya di form cek status pendaftaran sebelum login',
    evidence: 'src/pages/Home.tsx',
  },
];

const ROLE_FLAGS = [
  ['anon', 'anon_exec'],
  ['authenticated', 'auth_exec'],
  ['service_role', 'svc_exec'],
];

function walk(dir, out = []) {
  if (!fs.existsSync(dir)) return out;
  for (const e of fs.readdirSync(dir, { withFileTypes: true })) {
    const p = path.join(dir, e.name);
    if (e.isDirectory()) walk(p, out);
    else if (/\.(ts|tsx|js|mjs|cjs)$/.test(e.name)) out.push(p);
  }
  return out;
}

const usesRpc = (txt) => /\.rpc\s*\(|\brpc\s*\(|useRpc(Query|Mutation)?\s*\(/.test(txt);

/** Kumpulkan literal nama fungsi dari berkas yang memakai jalur RPC. */
function collectLiterals(files, dbNames) {
  const hits = new Map(); // name → Set(relPath)
  for (const f of files) {
    const txt = fs.readFileSync(f, 'utf8');
    if (!usesRpc(txt)) continue;
    const rel = path.relative(ROOT, f).replace(/\\/g, '/');
    const lines = txt.split(/\r?\n/);
    for (let i = 0; i < lines.length; i++) {
      const line = lines[i];
      const t = line.trim();
      if (t.startsWith('//') || t.startsWith('*')) continue;
      for (const name of dbNames) {
        if (line.includes(`'${name}'`) || line.includes(`"${name}"`) || line.includes('`' + name + '`')) {
          if (!hits.has(name)) hits.set(name, new Set());
          hits.get(name).add(`${rel}:${i + 1}`);
        }
      }
    }
  }
  return hits;
}

/** Buang komentar SQL supaya nama di komentar tidak dihitung sebagai pemanggilan. */
const stripSqlComments = (s) =>
  String(s || '')
    .replace(/\/\*[\s\S]*?\*\//g, ' ')
    .replace(/--[^\n]*/g, ' ');

const CALL_IDENT = /\b([A-Za-z_][A-Za-z0-9_]*)\s*\(/g;

/** Nama fungsi yang dipanggil di dalam badan prosrc (huruf kecil). */
function bodyCallNames(prosrc) {
  const body = stripSqlComments(prosrc);
  const out = new Set();
  let m;
  CALL_IDENT.lastIndex = 0;
  while ((m = CALL_IDENT.exec(body)) !== null) out.add(m[1].toLowerCase());
  return out;
}

async function loadCatalog() {
  if (CATALOG_PATH) {
    let parsed;
    try {
      parsed = JSON.parse(fs.readFileSync(CATALOG_PATH, 'utf8'));
    } catch (e) {
      console.error(`verify:acl-dependencies — FATAL: catalog-json tidak terbaca: ${e.message}`);
      process.exit(2);
    }
    if (!Array.isArray(parsed.functions) || parsed.functions.length === 0) {
      console.error('verify:acl-dependencies — FATAL: catalog-json tanpa "functions" berisi.');
      process.exit(2);
    }
    console.log(`  (catalog-json: ${CATALOG_PATH})`);
    return {
      fns: { rows: parsed.functions, rowCount: parsed.functions.length },
      policies: Array.isArray(parsed.policies) ? parsed.policies : [],
      close: async () => {},
    };
  }

  const url = process.env.DATABASE_URL;
  if (!url) {
    console.error('verify:acl-dependencies — FATAL: DATABASE_URL tidak ada (tidak bisa diverifikasi).');
    process.exit(2);
  }

  const client = new pg.Client({ connectionString: url });
  try {
    await client.connect();
  } catch (e) {
    console.error('verify:acl-dependencies — FATAL: koneksi DB gagal:', e.message);
    process.exit(2);
  }

  const fns = await client.query(`
    SELECT p.oid, p.proname, p.prosecdef, p.prosrc,
           has_function_privilege('authenticated', p.oid, 'EXECUTE') AS auth_exec,
           has_function_privilege('anon', p.oid, 'EXECUTE') AS anon_exec,
           has_function_privilege('service_role', p.oid, 'EXECUTE') AS svc_exec
    FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
    WHERE n.nspname = 'public'`);

  const pol = await client.query(
    `SELECT tablename, policyname, qual, with_check FROM pg_policies WHERE schemaname='public'`,
  );

  return { fns, policies: pol.rows, close: () => client.end() };
}

async function main() {
  const catalog = await loadCatalog();
  const { fns } = catalog;

  if (fns.rowCount === 0) {
    console.error('verify:acl-dependencies — FATAL: katalog fungsi kosong (schema public).');
    await catalog.close();
    process.exit(2);
  }

  const byName = new Map();
  const byLower = new Map();
  for (const r of fns.rows) {
    if (!byName.has(r.proname)) byName.set(r.proname, []);
    byName.get(r.proname).push(r);
    byLower.set(r.proname.toLowerCase(), r.proname);
  }

  const dbNames = [...byName.keys()];
  const srcFiles = walk(path.join(ROOT, 'src'));
  const edgeFiles = walk(path.join(ROOT, 'supabase', 'functions'));

  const srcHits = collectLiterals(srcFiles, dbNames);
  const edgeHits = collectLiterals(edgeFiles, dbNames);

  // ── K1: batas bawah deteksi. Berkas ada, tapi nol nama terdeteksi = pola rusak.
  if (srcFiles.length > 0 && srcHits.size === 0) {
    console.error('verify:acl-dependencies — FATAL: 0 nama RPC terdeteksi di src/ padahal berkas ada.');
    console.error('  Pola deteksi (.rpc(/useRpc/…) kemungkinan berubah — guard tidak boleh hijau diam.');
    await catalog.close();
    process.exit(2);
  }
  if (edgeFiles.length > 0 && edgeHits.size === 0) {
    console.error('verify:acl-dependencies — FATAL: 0 nama RPC terdeteksi di supabase/functions/.');
    await catalog.close();
    process.exit(2);
  }

  const polText = catalog.policies.map((r) => ({
    label: `${r.tablename}.${r.policyname}`,
    text: `${r.qual || ''} ${r.with_check || ''}`,
  }));

  const violations = [];
  const infos = [];

  // ── Aturan 1: src → authenticated ────────────────────────────────────────
  for (const [name, locs] of srcHits) {
    const overloads = byName.get(name) || [];
    if (overloads.length === 0) continue; // literal yang bukan nama fungsi DB
    if (!overloads.some((o) => o.auth_exec)) {
      violations.push({
        rule: 'src→authenticated',
        name,
        detail: `EXECUTE authenticated=false untuk semua ${overloads.length} overload`,
        evidence: [...locs].slice(0, 3),
      });
    }
  }

  // ── Aturan 2: PRE_AUTH → anon ───────────────────────────────────────────
  for (const p of PRE_AUTH_RPCS) {
    const overloads = byName.get(p.name) || [];
    if (overloads.length === 0) {
      violations.push({
        rule: 'pre-auth-listed-but-missing',
        name: p.name,
        detail: 'terdaftar di PRE_AUTH_RPCS tapi tidak ada di DB (daftar basi)',
        evidence: [p.evidence],
      });
      continue;
    }
    if (!srcHits.has(p.name)) {
      violations.push({
        rule: 'pre-auth-listed-but-unused',
        name: p.name,
        detail: 'terdaftar di PRE_AUTH_RPCS tapi namanya tidak muncul di berkas pemanggil RPC src/',
        evidence: [p.evidence],
      });
    }
    if (!overloads.some((o) => o.anon_exec)) {
      violations.push({
        rule: 'pre-auth→anon',
        name: p.name,
        detail: `EXECUTE anon=false (${p.reason})`,
        evidence: [p.evidence],
      });
    }
    if (!overloads.some((o) => o.auth_exec)) {
      violations.push({
        rule: 'pre-auth→authenticated',
        name: p.name,
        detail: 'EXECUTE authenticated=false (sesudah login tetap harus bisa)',
        evidence: [p.evidence],
      });
    }
  }

  // ── Aturan 3: edge → service_role ───────────────────────────────────────
  for (const [name, locs] of edgeHits) {
    const overloads = byName.get(name) || [];
    if (overloads.length === 0) continue;
    if (!overloads.some((o) => o.svc_exec)) {
      violations.push({
        rule: 'edge→service_role',
        name,
        detail: 'EXECUTE service_role=false untuk semua overload',
        evidence: [...locs].slice(0, 3),
      });
    }
  }

  // ── Aturan 4: policy RLS → authenticated ────────────────────────────────
  const rlsSeen = new Set();
  for (const [name, overloads] of byName) {
    const re = new RegExp(`\\b${name}\\s*\\(`, 'i');
    const refs = polText.filter((p) => re.test(p.text));
    if (refs.length === 0) continue;
    if (rlsSeen.has(name)) continue;
    rlsSeen.add(name);
    if (!overloads.some((o) => o.auth_exec)) {
      violations.push({
        rule: 'rls→authenticated',
        name,
        detail: `dirujuk policy RLS (${refs.map((r) => r.label).join(', ')}) tapi EXECUTE authenticated=false`,
        evidence: refs.slice(0, 3).map((r) => r.label),
      });
    }
  }

  // ── Aturan 6 (K4): badan fungsi → fungsi yang dipanggil ─────────────────
  // SECURITY INVOKER berarti isi badan berjalan dengan hak pemanggil, jadi
  // setiap role yang boleh memanggil fungsi luar WAJIB juga boleh memanggil
  // fungsi di dalam badannya. Fungsi SECURITY DEFINER dilewati (berjalan
  // sebagai owner).
  let bodyEdges = 0;
  for (const caller of fns.rows) {
    if (caller.prosecdef) continue;
    const refs = bodyCallNames(caller.prosrc);
    if (refs.size === 0) continue;
    for (const ref of refs) {
      const realName = byLower.get(ref);
      if (!realName || realName === caller.proname) continue;
      const callees = byName.get(realName) || [];
      bodyEdges++;
      for (const [role, flag] of ROLE_FLAGS) {
        if (!caller[flag]) continue;
        if (!callees.some((o) => o[flag])) {
          violations.push({
            rule: `body→${role}`,
            name: caller.proname,
            detail:
              `memanggil ${realName}() tapi ${realName} tidak EXECUTE untuk ${role} ` +
              `(pemanggil SECURITY INVOKER, ${role} boleh memanggilnya)`,
            evidence: [`pg_proc ${caller.oid}: ${caller.proname}()`],
          });
        }
      }
    }
  }

  // ── INFO: trigger & cron (tidak butuh EXECUTE role) ─────────────────────
  const trgNames = new Set();
  if (!CATALOG_PATH) {
    const client = new pg.Client({ connectionString: process.env.DATABASE_URL });
    await client.connect();
    try {
      const trg = await client.query(`
        SELECT t.tgfoid AS oid
        FROM pg_trigger t JOIN pg_class rel ON rel.oid = t.tgrelid
        WHERE NOT t.tgisinternal`);
      for (const r of trg.rows) {
        const f = fns.rows.find((x) => x.oid === r.oid);
        if (f) trgNames.add(f.proname);
      }
      let cronInfo = 'cron.job tidak terbaca (diabaikan, INFO)';
      try {
        const cron = await client.query('SELECT jobname FROM cron.job');
        cronInfo = `cron jobs (INFO, jalan sebagai postgres): ${cron.rows.length}`;
      } catch { /* cron schema tidak ada → INFO */ }
      infos.push(cronInfo);
    } finally {
      await client.end();
    }
  }
  if (trgNames.size) infos.push(`trigger functions (INFO, dieksekusi mesin): ${[...trgNames].join(', ')}`);

  const summary = {
    generated_at: new Date().toISOString(),
    checked: {
      db_functions: fns.rowCount,
      body_calls: bodyEdges,
      src_rpc_names: srcHits.size,
      edge_rpc_names: edgeHits.size,
      rls_referenced_functions: rlsSeen.size,
      policies: catalog.policies.length,
      src_files: srcFiles.length,
      edge_files: edgeFiles.length,
    },
    violations,
    infos,
  };

  if (JSON_ONLY) {
    console.log(JSON.stringify(summary, null, 2));
  } else {
    console.log('=== verify:acl-dependencies — P1-POST-HARDENING-AUDIT (Tahap 1) ===');
    console.log(
      `\n  fungsi DB        : ${summary.checked.db_functions}\n` +
        `  panggilan di badan: ${summary.checked.body_calls} busur\n` +
        `  RPC dari src/    : ${srcHits.size} nama\n` +
        `  RPC dari edge    : ${edgeHits.size} nama\n` +
        `  fungsi di RLS    : ${rlsSeen.size}\n` +
        `  policy RLS       : ${catalog.policies.length}`,
    );
    for (const i of infos) console.log(`  INFO ${i}`);
    if (violations.length === 0) {
      console.log('\n=== RINGKASAN: 0 pelanggaran ===');
      console.log(
        'verify:acl-dependencies OK — setiap fungsi yang dirujuk RLS/src/edge/badan fungsi lain bisa dieksekusi role pemanggilnya.',
      );
    } else {
      console.log(`\n=== PELANGGARAN: ${violations.length} ===`);
      for (const v of violations) {
        console.log(`  VIOLATION [${v.rule}] ${v.name} — ${v.detail}`);
        for (const e of v.evidence) console.log(`      ${e}`);
      }
      console.log('\n=== RINGKASAN: ' + violations.length + ' pelanggaran ===');
      console.log('verify:acl-dependencies MERAH — tambahkan GRANT (dan gate/scope bila perlu) atau perbaiki rujukannya.');
    }
  }

  await catalog.close();
  process.exit(violations.length === 0 ? 0 : 1);
}

main().catch((e) => {
  console.error('verify:acl-dependencies — FATAL:', e.message);
  process.exit(2);
});
