# P1-TABLE-AUDIT — Rekomendasi per tabel (2026-12-11)

> Tujuan: bahan keputusan user — **buka policy SELECT** atau **deny** untuk 62 tabel
> yang tidak punya policy SELECT (audit 2026-10-18).
> Sumber data: `.agents/logs/audit-61-tables-2026-10-18.json`.

## Ringkasan

- **62** tabel tanpa policy SELECT di audit. **9** sudah tidak ada di live (sudah DROP).
- **53** tabel masih ada; **semuanya** sudah punya policy `deny_select_all` (explicit deny).
- **0** tabel dibaca frontend lewat PostgREST (`.from(` di `src/` = 0 untuk tabel ini).
- **0** tabel dibaca edge dengan JWT user. Edge yang menyentuh tabel ini memakai `service_role`
  (bypass RLS). Semua pembacaan lain lewat `SECURITY DEFINER` (juga bypass RLS).
- **Kesimpulan: tidak ada tabel yang perlu dibuka.** Rekomendasi: **DENY untuk 53 tabel yang
  masih ada** (status sekarang). 9 tabel C_DEAD tetap DROP (sudah dilakukan).

Bukti live (query `pg_class` + `pg_policy`, 2026-12-11): 53/62 ada, `selpol=1 deny_select_all`
untuk semua; 9 `MISSING`.

## Tabel rekomendasi

Kolom: bucket (B=hanya DEFINER, E=cabang policy laten, D=review, C=dead), baris (audit),
konsumen, rekomendasi. `MISSING` = sudah tidak ada di live.

| Tabel | Bucket | Baris | Konsumen | Rekomendasi |
|---|---|---|---|---|
| `admin_division_access` | B | 0 | baca DEFINER (1 RPC) | DENY |
| `admin_roles` | E | 7 | baca DEFINER (6); tulis DEFINER (3) | DENY |
| `announcements` | B | 0 | baca DEFINER (7); tulis DEFINER (2) | DENY |
| `approval_config` | B | 0 | baca DEFINER (2) | DENY |
| `approval_instances` | C | 0 | DEAD | DROP (MISSING) |
| `asset_assignments` | B | 0 | baca DEFINER (2); tulis DEFINER (2) | DENY |
| `audit_chain` | B | 0 | baca DEFINER (1) | DENY |
| `audit_log_owner` | B | 0 | baca DEFINER (5); tulis DEFINER (8) | DENY |
| `badges` | B | 0 | baca DEFINER (3) | DENY |
| `branding` | B | 1 | baca DEFINER (2); tulis DEFINER (1) | DENY |
| `budget_allocation` | B | 0 | baca DEFINER (2) | DENY |
| `business_unit_modules` | B | 61 | baca DEFINER (8); tulis DEFINER (3) | DENY |
| `business_units` | B | 4 | baca DEFINER (8); tulis DEFINER (6) | DENY |
| `certifications` | B | 0 | baca DEFINER (6) | DENY |
| `config_categories` | B | 10 | baca DEFINER (1) | DENY |
| `corporate_licenses` | B | 0 | baca DEFINER (1) | DENY |
| `data_retention_rules` | B | 0 | baca DEFINER (3); tulis DEFINER (1) | DENY |
| `disciplinary_records` | B | 0 | baca DEFINER (1) | DENY |
| `employee_mutations` | B | 0 | baca DEFINER (1) | DENY |
| `exit_interviews` | B | 0 | baca DEFINER (2); tulis DEFINER (2) | DENY |
| `facility_requests` | B | 0 | tulis DEFINER (3) | DENY |
| `final_settlements` | B | 0 | baca DEFINER (1) | DENY |
| `forum_posts` | B | 0 | baca DEFINER (1); tulis DEFINER (2) | DENY |
| `forum_replies` | B | 0 | tulis DEFINER (1) | DENY |
| `headcount_plans` | B | 0 | baca DEFINER (2) | DENY |
| `hr_production` | B | 0 | baca DEFINER (1) | DENY |
| `hr_safety_incidents` | B | 0 | baca DEFINER (1) | DENY |
| `idx_nrp` | C | 0 | DEAD | DROP (MISSING) |
| `integrations` | B | 0 | baca DEFINER (3); tulis DEFINER (2) | DENY |
| `legal_documents` | B | 0 | baca DEFINER (1) | DENY |
| `login_attempts` | B | 11 | baca DEFINER (8); tulis DEFINER (6) | DENY |
| `module_definitions` | B | 155 | baca DEFINER (7) | DENY |
| `notification_config` | B | 12 | baca DEFINER (2); tulis DEFINER (1) | DENY |
| `notifications` | B | 0 | tulis DEFINER (4); edge service_role (1) | DENY |
| `onboarding_tasks` | B | 0 | baca DEFINER (1); tulis DEFINER (1) | DENY |
| `performance_notes` | B | 0 | baca DEFINER (4); tulis DEFINER (2) | DENY |
| `push_subscriptions` | D | 0 | edge service_role (1) | DENY |
| `rate_limits` | B | 3 | baca DEFINER (1); tulis DEFINER (2) | DENY |
| `referrals` | B | 0 | baca DEFINER (2); tulis DEFINER (1) | DENY |
| `reimbursements` | B | 0 | baca DEFINER (1); tulis DEFINER (2) | DENY |
| `reviews_360` | B | 0 | baca DEFINER (1) | DENY |
| `role_codes` | D | 13 | tanpa konsumen | DENY |
| `role_page_access` | D | 48 | tanpa konsumen | DROP (MISSING) |
| `salary_adjustments` | B | 0 | baca DEFINER (1) | DENY |
| `schema_migrations` | B | 209 | baca DEFINER (3); tulis DEFINER (1) | DENY + FORCE RLS |
| `screening_results` | B | 0 | baca DEFINER (1) | DENY |
| `security_audit_log` | C | 0 | DEAD | DROP (MISSING) |
| `session_store` | D | 0 | tanpa konsumen | DROP (MISSING) |
| `settings` | B | 1 | baca DEFINER (1); tulis DEFINER (1); edge service_role (1) | DENY |
| `shift_swaps` | B | 0 | tulis DEFINER (1) | DENY |
| `simulations` | B | 0 | tulis DEFINER (1) | DENY |
| `sites` | B | 4 | baca DEFINER (2) | DENY |
| `support_tickets` | B | 0 | baca DEFINER (1); tulis DEFINER (1) | DENY |
| `survey_responses` | B | 0 | baca DEFINER (1); tulis DEFINER (1) | DROP (MISSING) |
| `system_announcements` | B | 0 | baca DEFINER (4); tulis DEFINER (2) | DENY |
| `system_bootstrap` | C | 0 | DEAD | DROP (MISSING) |
| `system_changelog` | B | 0 | baca DEFINER (2); tulis DEFINER (1) | DENY |
| `system_owner_identity` | E | 1 | baca DEFINER (8); edge service_role (1) | DENY |
| `team_budgets` | C | 0 | DEAD | DROP (MISSING) |
| `ticket_comments` | C | 0 | DEAD | DROP (MISSING) |
| `travel_requests` | B | 0 | baca DEFINER (2); tulis DEFINER (2) | DENY |
| `user_consents` | B | 0 | baca DEFINER (1); tulis DEFINER (1) | DENY |

## Catatan keputusan

- **Buka SELECT hanya jika** fitur baru akan membaca tabel ini langsung lewat PostgREST
  (`.from('...')` di `src/`) atau edge dengan JWT user. Saat ini tidak ada.
- Tabel dengan baris > 0 dan dibaca DEFINER (`module_definitions` 155, `business_unit_modules` 61,
  `schema_migrations` 209, `admin_roles` 7, dll.) **tidak butuh** policy SELECT — RPC DEFINER
  dan `service_role` bypass RLS.
- Satu inkonsistensi minor: `schema_migrations` RLS aktif tapi **tidak FORCE**; rekomendasi
  tambahkan FORCE RLS (pola sama dengan `role_codes` di migrasi 358).
