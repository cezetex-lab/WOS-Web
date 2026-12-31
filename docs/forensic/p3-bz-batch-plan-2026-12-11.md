# P3-F14-BZ — rencana batch sisa dead-code (2026-12-11)

> Sumber nama: `docs/forensic/dead-functions-234.md` (232 nama unik). Live 2026-12-11: **157**.
> 43 nama sudah masuk kelas berisiko (`docs/forensic/p3-bz-risky-families-2026-12-11.md`) dan **tidak** ada di rencana ini.
> Sisa setelah kelas berisiko: **114 nama**. Probe: `.agents/scripts/p3-bz-remaining-plan.mjs`,
> output mentah `.agents/logs/p3-bz-remaining-plan.log`.
>
> Semua nama di bawah: 0 rujukan di 7 sumber, `auth_exec=false`. Rencana ini **belum** dijalankan.
> Tiap batch tetap wajib: probe ulang 7 sumber → dry-run → apply migrasi → regenerasi baseline → gate → commit → push.
> Gate tiap batch (urut, semua harus hijau sebelum commit): `npm run check:types` 0 error, `npm run build` EXIT 0,
> `npm run verify:rpc-keys` failures=0, `npm run verify:artifacts` 0 drift, **`npm run verify:numeric` 0 drift**,
> `npm run verify:test-count` 0 drift. `verify:numeric` memindai semua `.md` ter-track, jadi ia yang menangkap
> angka dokumen yang tertinggal — jangan tunggu CI (`verify:artifacts` hanya menjaga `ARCHITECTURE.md`).

## Ringkasan urutan batch (risiko naik)

| Batch | Isi | Jumlah | Risiko | Alasan |
|---|---|---|---|---|
| 9 | webhook/vendor | 5 | Rendah | Duplikat lama; UI Integrations memakai `admin_*` |
| 10 | katalog + pembaca worker (read-only) | 23 | Rendah | Hanya baca; pengganti mudah dicek per layar |
| 11 | pembaca dashboard/analitik (read-only) | 31 | Sedang | Banyak dipakai laporan; cek nama pengganti dulu |
| 12 | penulis alur HR | 18 | Sedang-tinggi | Menulis data; cocokkan penulis pengganti per alur |
| 13 | admin tulis + unggah dokumen | 17 | Tinggi | Menulis dan menyentuh approval; uji per kelompok kecil |
| — | **perlu dicek dulu** | 25 | Tertinggi | Data sensitif, role, uang, atau jalur dinamis |

## Batch 9 — webhook/vendor (5)

`create_webhook`, `list_webhooks`, `trigger_webhook`, `create_vendor`, `list_vendors`

Bukti konsumen: `src/features/platform/integrations/Integrations.tsx` memakai `admin_get_webhooks`,
`admin_create_webhook`, `admin_get_webhook_logs`. Vendor tidak punya UI.

## Batch 10 — katalog + pembaca worker (23) — ✅ SELESAI 2026-12-12 (migrasi 366, checksum `68daa68f…`; public functions 581 → 558)

`get_badges_leaderboard`, `get_coaching_catalog`, `get_document_types`, `get_emergency_procedures`,
`get_legal_documents`, `get_penalty_matrix`, `get_training_catalog`, `get_vacancy_list`,
`get_benefit_catalog`, `get_compliance_catalog`, `get_approval_config`, `get_worker_capability`,
`get_worker_career`, `get_worker_exit`, `get_worker_notifications`, `get_worker_relations`,
`get_worker_skills`, `get_employee_custom_fields`, `get_employee_documents`, `get_employee_mutations`,
`get_capability_gap`, `get_competency_matrix`, `get_people_search`

Cek per batch: pastikan tiap katalog punya reader pengganti yang dipakai layar (mis. `admin_get_master_data`
untuk master data, `get_onboarding_tasks` untuk alur onboarding).

## Batch 11 — pembaca dashboard/analitik (31) — ✅ SELESAI 2026-12-12 (migrasi 368, checksum `a98c8d87…`; 30 nama / 31 signature DROP, functions 558 → 527). `admin_get_kpi_by_division` DITAHAN (`auth_exec=true`, butuh keputusan user).

`get_dashboard_cached`, `get_dashboard_data`, `get_financial_stats`, `get_financial_trend`,
`get_realtime_alerts`, `get_realtime_notifications`, `get_kpi_calc_log`, `get_kpi_calc_log_all`,
`get_kpi_config_all`, `admin_get_kpi_by_division`, `admin_get_headcount_plan`, `get_headcount_plans`,
`get_ceo_command_data`, `get_ceo_email`, `get_hr_command_data`, `get_manager_command_data`,
`get_executive_brief`, `get_action_center`, `get_monthly_snapshot_trend`, `get_compliance_rate`,
`get_turnover_data`, `get_workforce_health_score`, `get_equipment_util`, `get_cost_per_unit`,
`get_production_output`, `get_plantation_harvest`, `get_irrigation_data`, `get_edp_data`,
`get_subtree_data`, `get_continuous_performance`, `get_preview_data`

Cek per batch: cocokkan dengan reader live dashboard (`get_dashboard_*` versi baru, `get_analytics_*`).
`get_preview_data` dipakai hanya oleh UI pratinjau; pastikan pratinjau sudah pakai jalur lain.

## Batch 12 — penulis alur HR (18) — ✅ SELESAI 2026-12-12 (migrasi 370, checksum `2e58afae…`; 18 fungsi DROP, semua `auth_exec=false`, functions 527 → 508)

`create_exit_interview`, `create_overtime_request`, `create_reimbursement`, `create_shift_swap`,
`create_travel_request`, `submit_exit_interview`, `submit_referral`, `submit_reimbursement`,
`submit_resignation`, `submit_travel_request`, `submit_voice`, `request_letter`, `request_shift_swap`,
`request_training`, `send_recognition`, `add_perf_note`, `complete_onboarding_task`, `offline_sync_push`

Cek per alur (penulis pengganti harus ada sebelum DROP):

| Alur | Penulis mati | Pengganti yang dipakai UI |
|---|---|---|
| Cuti/lembur/reimburse/travel | `create_overtime_request`, `create_reimbursement`, `submit_reimbursement`, `create_travel_request`, `submit_travel_request` | `RequestsList` → RPC request terpadu (cek nama di `RequestsList.tsx`) |
| Tukar shift | `create_shift_swap`, `request_shift_swap` | `admin_approve_shift_swap` / `admin_reject_shift_swap` di `DetailPageFactory.tsx` |
| Onboarding | `complete_onboarding_task` | `get_onboarding_tasks` di `OnboardingWorkflow.tsx` |
| Exit interview | `create_exit_interview`, `submit_exit_interview` | cek `OffboardingWorkflow` / `admin_get_exit_interviews` |
| Suara/referral/recognition/letter | `submit_voice`, `submit_referral`, `send_recognition`, `request_letter` | cek layar terkait; bila tidak ada pengganti, tahan |
| Penilaian | `add_perf_note` | `admin_*` penilaian; cek dulu |
| Sinkron offline | `offline_sync_push` | cek pemakaian service worker |

## Batch 13 — admin tulis + unggah dokumen (17) — ✅ SELESAI 2026-12-12 (migrasi 371, checksum `5592e6e0…`; 17 fungsi DROP, semua `auth_exec=false`, functions 508 → 491)

`admin_broadcast_announcement`, `admin_bulk_approve`, `admin_bulk_approve_pending`,
`admin_bulk_reject_pending`, `admin_candidate_pipeline`, `admin_manage_vacancies`, `admin_get_pending`,
`get_pending_approvals`, `get_shift_swaps`, `get_timesheets`, `get_travel_requests`, `get_work_schedule`,
`get_active_system_announcements`, `get_calendar_holidays`, `update_company_config_bulk`,
`upload_document`, `upsert_document`

Batch ini menyentuh approval dan penyimpanan dokumen. Jalankan per kelompok kecil (3–5 nama), bukan sekaligus.
`upload_document`/`upsert_document` dicek lawan edge storage; bila edge memakai tabel langsung, aman.

## Perlu dicek dulu (25) — jangan DROP tanpa keputusan

> **2026-12-12:** 5 nama sudah diputuskan DROP dan diterapkan di migrasi **372** (`admin_get_certifications`, `get_assets`, `get_final_settlement`, `get_near_miss_data`, `get_user_bu_id`). Sisa **20 nama**: 9 tahan + 11 butuh keputusan produk. Bukti: `.agents/logs/drop5-check.log`, `.agents/logs/review25-evidence.log`.

| Nama | Alasan cek |
|---|---|
| `admin_set_role`, `admin_pusat_manage_admin` | Mengubah role/akses admin; risiko eskalasi |
| `admin_get_whistleblower` | Data whistleblower (rahasia) |
| `admin_get_certifications` | Sertifikasi karyawan; cek layar dan kebijakan akses |
| `admin_get_payroll_secure`, `get_salary_adjustments`, `get_compensation_intelligence` | Data gaji; cek kebijakan akses |
| `get_worker_medical` | Data medis (PDP) |
| `get_disciplinary_records`, `get_final_settlement`, `get_near_miss_data` | Data personal/insiden |
| `get_exit_interviews`, `get_audit_chain` | Jejak audit dan exit |
| `get_assets`, `get_master_data`, `get_config_value`, `get_user_bu_id` | Dipakai lintas layar dengan nama lain |
| `download_payslip`, `download_tax_form` | Unduhan slip/pajak; cek jalur PDF |
| `check_rate_limit` (2 overload) | Guard keamanan; cek pemanggil edge |
| `record_login_attempt` | Jejak login; mungkin dipakai trigger |
| `validate_license` | Keluarga lisensi (kelas berisiko) |
| `update_ai_task_status` | Keluarga AI (kelas berisiko) |
| `run_workforce_simulation` | Menulis hasil simulasi; cek jadwal/cron |
| `check_contract_expiry` | Mungkin dipakai cron notifikasi |

## Audit ulang live 2026-12-31

- Live: 431 fungsi public, 303 migrasi (max 380), 202 tabel non-partisi.
- 62 nama keluarga berisiko: 0 tersisa (semua sudah DROP).
- Daftar `review25`: 24 dari 25 sudah tidak ada; sisa `admin_set_role` (auth_exec=false, 0 rujukan).
- Rincian 44 fungsi tanpa EXECUTE: `docs/forensic/no-auth-44-inventory-2026-12-31.md`.

## Catatan bukti

- Nama di daftar `dead-functions-234.md` berjumlah 232, bukan 234 (duplikat/baris catatan).
- 5 nama dari daftar sudah tidak ada di DB sebelum rencana ini.
- Angka 114 = 157 live − 43 live kelas berisiko.
