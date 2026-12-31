# 44 fungsi tanpa EXECUTE `authenticated` — inventaris & keputusan (2026-12-31)

> Probe read-only live (`pg_proc` + `pg_trigger` + `pg_policies` + `pg_views` + `cron.job` +
> pemindaian repo `src/`, `supabase/functions/`, `supabase/scripts/`, `scripts/`, `tests/`).
> Tidak ada perubahan ACL/DB dalam sesi ini.
>
> Live 2026-12-31: **431** fungsi public, **44** di antaranya `has_function_privilege('authenticated', oid, 'EXECUTE') = false`.
> Semua 44: `anon=false`, `service_role=true`, `postgres=true`. `verify:acl-dependencies` = 0 pelanggaran.
>
> **Kesimpulan:** 28 fungsi punya bukti pemakai (trigger/cron/edge/helper/fn/policy/scripts) → **by design, dipertahankan**.
> 16 fungsi tidak punya pemanggil aktif di repo/DB → **kandidat dead-code / butuh keputusan** (tidak di-DROP sesi ini).

## A. By design — dipertahankan (28)

| Fungsi | Bukti pemakai |
|---|---|
| `_generic_audit_trigger_fixed()` | trigger audit di 23 tabel (`trg_audit*`) |
| `fn_prevent_duplicate_owner()` | trigger `trg_prevent_duplicate_owner` di `user_roles` |
| `_get_caller_nrp()` | dipanggil 7 fungsi lain (internal authz) |
| `_is_admin_or_owner()` | dipakai 1 policy RLS + 8 fungsi lain |
| `_is_admin_or_owner_caller()` | dipanggil 7 fungsi lain (internal authz) |
| `admin_get_summary()` | edge `ai-copilot` (service_role) |
| `ai_check_rate_limit(text,integer,bigint)` | edge `ai-copilot` |
| `ai_record_query(text,integer)` | edge `ai-copilot` |
| `auto_reject_ot()` | dipanggil fungsi lain |
| `calculate_all_payroll(text)` | dipanggil fungsi lain; klaim roadmap |
| `calculate_payroll_components(text,text)` | dipanggil fungsi lain; klaim roadmap |
| `calculate_monthly_kpi(text)` | edge `cron-handler` |
| `calculate_workforce_health()` | edge `cron-handler` |
| `check_pkwt_expiry(integer)` | edge `cron-handler` + test integrasi |
| `cleanup_audit_log(integer)` | `cron.job` `cleanup-audit-log` |
| `cleanup_expired_otps()` | edge `gas-migration` |
| `cleanup_login_attempts()` | `cron.job` `cleanup-login-attempts` |
| `decrypt_pii(bytea)` | dipanggil fungsi lain + test integrasi |
| `export_payroll(text)` | dipanggil fungsi lain; klaim roadmap |
| `generate_attendance_summary(text)` | edge `cron-handler` + `gas-migration` |
| `get_owner_email()` | 4 skrip baseline/installer + 1 fungsi lain |
| `process_payroll_batch(text)` | edge `gas-migration` + test integrasi + klaim roadmap |
| `run_auto_healing()` | edge `cron-handler` + test integrasi |
| `run_daily_intelligence()` | dipanggil fungsi lain |
| `run_early_detection()` | edge `cron-handler` |
| `run_monthly_kpi(text)` | dipanggil fungsi lain |
| `verify_mfa_core(text,text)` | dipanggil fungsi lain (MFA) |
| `admin_set_role(text,integer,text,text)` | **keputusan produk** — satu-satunya sisa P3-F14-BZ (role/akses admin; 0 pemakai) |

Catatan: `admin_set_role` sengaja dimasukkan ke tabel ini karena statusnya OPEN di P3-F14-BZ
(butuh keputusan produk), bukan karena "by design".

## B. Tanpa pemanggil aktif — kandidat dead-code / butuh keputusan (16)

| Fungsi | Status | Catatan |
|---|---|---|
| `_audit_payroll_change()` | kandidat dead | fungsi trigger audit lama, 0 trigger terpasang, 0 rujukan |
| `_audit_role_change()` | kandidat dead | hanya disebut test audit trail, 0 trigger terpasang |
| `_generic_audit_trigger()` | kandidat dead | versi lama; trigger memakai `_generic_audit_trigger_fixed` |
| `_get_admin_bu_filter()` | kandidat dead | 0 rujukan policy/fungsi/repo |
| `authz_get_bu()` | kandidat dead | 0 rujukan policy/fungsi/repo; helper authz lama |
| `encrypt_pii(text)` | utilitas PII | service_role only; 0 pemanggil saat ini |
| `mask_pii(text)` | utilitas PII | service_role only; 0 pemanggil saat ini |
| `export_attendance(text)` | utilitas export | service_role only; 0 pemanggil |
| `export_employees()` | utilitas export | service_role only; 0 pemanggil |
| `export_leave()` | utilitas export | service_role only; 0 pemanggil |
| `export_org()` | utilitas export | service_role only; 0 pemanggil |
| `get_cached(text,integer)` | utilitas cache DB | service_role only; 0 pemanggil |
| `set_cache(text,jsonb,integer)` | utilitas cache DB | service_role only; 0 pemanggil |
| `log_owner_override(text,text,text,jsonb)` | utilitas audit owner | service_role only; 0 pemanggil |
| `mfa_verify_login(text,text)` | helper MFA | 0 pemanggil; edge `mfa-service` memakai tabel `mfa_factors` |
| `rls_auto_enable()` | helper DDL | 0 event trigger terpasang |

## Keputusan yang diambil (2026-12-31)

1. **ACL tidak diubah.** Semua 44 sudah fail-closed untuk `authenticated`/`anon` dan terbuka untuk
   `service_role`; tidak ada pelanggaran `verify:acl-dependencies`.
2. **28 fungsi by design dipertahankan** (bukti di tabel A).
3. **16 fungsi tanpa pemanggil** tidak di-DROP. Kandidat dead-code (`_audit_payroll_change`,
   `_audit_role_change`, `_generic_audit_trigger`, `_get_admin_bu_filter`, `authz_get_bu`) dan
   utilitas service_role (PII/export/cache/owner/MFA/DDL) menunggu keputusan produk; bila
   disetujui DROP, jalankan protokol §0.17 (dry-run → STOP → apply).
