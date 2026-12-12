# Alur_Bisnis.md — Core Bisnis insightWOS (WOS-Web)

> Dokumen ini menjelaskan **core bisnis** aplikasi insightWOS: siapa penggunanya, modul apa yang ada,
> bagaimana data mengalir dari input worker sampai laporan owner, dan proses bisnis end-to-end yang
> didukung sistem. Sumber: kode live `src/`, `ARCHITECTURE.md`, `ROADMAP.md`, `FuturePlans.md`.

---

## 1. Ringkasan Aplikasi

- **Nama**: insightWOS (WOS-Web) — *Workforce Intelligence Platform*.
- **Domain**: HR / Workforce Management System (WMS) dengan fokus industri (mining, estate, mill).
- **Asal**: migrasi dari Google Apps Script ke React + Supabase.
- **Frontend**: React + Vite, deploy Vercel (`insightwos.vercel.app`), repo `cezetex-lab/WOS-Web`, branch `migrasi-vite`.
- **Backend**: Supabase (PostgreSQL, Auth, Storage, Edge Functions, Realtime).
- **Database live**: 202 tabel, 428 fungsi public, 298 migrasi, RLS aktif di semua tabel, 281 policy.
- **Seed**: 17 worker (NRP001–NRP010 + NRP100–106); NRP001 = admin_pusat + worker.
- **Tier**: model akses berbasis tier (FREE → ENTERPRISE) dan role (L1–L5).
- **Visi jangka panjang**: bersaing dengan Workday/SAP/ADP di segmen mining/industri Indonesia.

---

## 2. Persona & Peran (Role)

### 2.1 Area Akses (3 area)
| Area | Route | Siapa |
|---|---|---|
| Worker | `/worker` | Karyawan (role worker) |
| Admin | `/admin` | Admin HR / operasional / owner |
| Dashboard | `/dashboard` | Admin & owner (KPI agregat) |
| OwnerDashboard | (owner) | Pemilik (konfigurasi global, branding, audit) |

### 2.2 Role Bisnis
- **worker** — karyawan biasa, input data harian.
- **admin_pusat / admin_operasional / admin_hrd / hrd** — pengelola HR & operasional.
- **owner** — pemilik perusahaan, akses lintas-BU, konfigurasi global.
- **manager** — atasan langsung (approval, team dashboard).

### 2.3 Isolasi 3 Layer (JANGAN dilemahkan)
1. **Layer 1 — RoleGuard** (route level): `/admin` → admin*/owner; `/worker` → worker; `/dashboard` → admin*/owner.
2. **Layer 2 — Page useEffect**: cek `session.entry` (admin/worker/dashboard), mismatch → redirect `/`.
3. **Layer 3 — DB authz**: `authz_current_nrp()` (JWT NRP), `authz_check_admin()` (role), `authz_in_scope()` (BU scope).

### 2.4 Tier Akses (FREE → ENTERPRISE)
Tier menentukan modul yang aktif (`get_enabled_modules(p_area)`), menu yang tampil (`menu-builder`), dan fitur lanjutan (cache level 3–5 via Upstash).

---

## 3. Arsitektur Sistem (ringkas)

```
Frontend (React + Vite)  ──Supabase JS v2──►  Supabase Backend
  src/pages: Home, Admin, Worker, Dashboard, OwnerDashboard
  src/features: core / industry / intelligence / governance / platform
  src/lib: supabase-browser, rpc, validation, design-system, types
                                                    │
                                                    ▼
  Auth: email+password + OTP + MFA TOTP
  DB: 202 tabel, 428 fungsi, RLS semua tabel
  Edge Functions: password-reset, worker-auth-sync, ai-copilot, mfa-service
  Storage: dokumen karyawan, payslip (future)
  Realtime: subscriptions (future: team chat)
```

**Kontrak sesi client (v2)**: key `wos_user_v2`, tanpa token app-level, `expires_at` wajib; edge `worker-auth-sync` menukar password internal menjadi sesi Supabase.

**Auth flow worker**: login email+password → RPC `login_worker_by_email` → fast path `signInWithPassword` → fallback edge `worker-auth-sync`. Email sintetis = `lower(trim(nrp))@insightwos.internal`. Admin = email real `@insightwos.com`.

---

## 4. Modul Bisnis

### 4.1 Core (HR Workforce) — `src/features/core`
| Submodul | Komponen UI | Proses bisnis |
|---|---|---|
| people | Employees, WorkerProfile, ReferralPage | Data master karyawan, profil, referral |
| organization | DivisionsManagement, MasterDataPage, OrgChart, OrgSubtree | Struktur organisasi, divisi, master data |
| attendance | AdminAttendance, TimesheetManagement, WorkerAttendance | Absensi, timesheet |
| leave | LeaveManagement, WorkerLeave | Cuti & izin |
| overtime | OvertimeManagement, WorkerOvertime | Lembur |
| payroll | Payroll, WorkerPayroll, CompensationIntel, IncentiveCalc | Penggajian, kompensasi, insentif |
| performance | Kpi, Okrs, ContinuousPerf, PerformanceTrend, PerformanceNotes, Review360, WorkerKpi, WorkerReview360 | KPI, OKR, penilaian kinerja, review 360 |
| career | CareerDevelopment, CareerPathPage, SuccessionPlanning | Pengembangan karier, succession |
| talent | BadgesPage, CertificationsPage, TalentMarketPage, WorkerCareer | Sertifikasi, badge, talent market |
| learning | LearningManagement, TrainingForm, WorkerLearning | Pelatihan & pengembangan |
| engagement | ForumDiskusi, SurveyPage, VoiceIdeasPage, WhistleblowingPage | Forum, survei, ide, whistleblowing |
| recruitment | OnboardingWorkflow, PipelineKanban, RecruitmentDashboard, ScreeningPage | Rekrutmen, onboarding |
| offboarding | Offboarding | Offboarding & settlement |
| workforce | ShiftSchedule, TaskBoard, TimesheetPage, WorkerActivities | Shift, tugas, aktivitas |

### 4.2 Industry — `src/features/industry`
| Industri | Komponen |
|---|---|
| **Mining** | MiningAdminDashboard, ProductionDaily, SafetyK3, JobSafetyAnalysis, HeavyEquipment, SimperPage, FatigueMonitor, EmergencyProcedures |
| **Estate (Perkebunan)** | EstateAdminDashboard, BlockManagement, HarvestRecord, Irrigation, Nursery, TransportTBS, FacilityRequest, MedicalCheckup |
| **Mill (Pabrik)** | MillAdminDashboard, AssetManagement, BoilerMonitor, BreakdownLog, MesinPress, PackingLog, PreventiveMaintenance, QcLab, ShiftSchedule |

### 4.3 Intelligence — `src/features/intelligence`
- **Analytics**: Analytics (KPI agregat: total workers, avg KPI, pending requests, high/low performers).
- **Forecasting**: TurnoverPrediction, WorkforceSimulation.

### 4.4 Governance — `src/features/governance`
- **Audit**: AuditChainPage, AuditLog (hash-chain audit).
- **Compliance**: BudgetPage, HeadcountPage.

### 4.5 Platform — `src/features/platform`
- **Auth**: MfaSetup, ResetPassword, WorkerChangePassword.
- **Authorization**: RoleMatrixPage.
- **Configuration**: ModuleManagement.
- **Exports**: ExportPage.
- **Integrations**: Integrations.
- **Settings**: Settings, FeatureFlagsPage, Wave1Settings.
- **Workflow**: ApprovalCenter, ApprovalWorkflow, MultiStepRequest, RequestsList.

---

## 5. Alur Bisnis Utama (Proses End-to-End)

### 5.1 Rantai Dampak Data (hafalkan)
```
Worker (input: absensi, izin, lembur, produksi, dokumen)
  → Admin (approval queue, koreksi, payroll run, master karyawan)
     → Dashboard (KPI agregat, monitoring, laporan)
        → Owner (analitik lintas-BU, branding, konfigurasi global, audit)
```
Satu perubahan di Worker hampir selalu berdampak ke Admin, Dashboard, dan Owner.

### 5.2 Onboarding Karyawan Baru
1. Admin membuat data karyawan di `employees_core` (base table; `employees_master` = view non-updatable).
2. Provision auth worker: email sintetis `nrp@insightwos.internal`, password internal, edge `worker-auth-sync` menukar ke sesi Supabase.
3. Penetapan role & permission (`user_role_assignments`, `RoleMatrixPage`).
4. Penetapan modul aktif per area (`get_enabled_modules`), tier perusahaan.
5. Karyawan login → sesi `wos_user_v2` dengan `entry=worker`.
6. Onboarding workflow (checklist, dokumen, task) — `OnboardingWorkflow`.

### 5.3 Absensi (Attendance)
1. Worker clock-in/out (`WorkerAttendance`) → tulis ke tabel absensi (partisi otomatis via `ensure_attendance_partitions()`).
2. Admin koreksi/monitor (`AdminAttendance`, `TimesheetManagement`).
3. Timesheet agregat (`TimesheetPage`).
4. KPI/monitoring Dashboard & Owner.
5. Industri: shift schedule (`ShiftSchedule` mill/mining), fatigue monitor (mining).

### 5.4 Cuti & Izin (Leave)
1. Worker ajukan cuti/izin (`WorkerLeave`).
2. Masuk approval queue Admin (`LeaveManagement`, `ApprovalCenter`).
3. Auto-approval rules (future: threshold/net-staffing).
4. Saldo cuti terupdate; laporan Dashboard/Owner.
5. Offboarding: sisa cuti dihitung di final settlement.

### 5.5 Lembur (Overtime)
1. Worker input lembur (`WorkerOvertime`).
2. Admin approve (`OvertimeManagement`).
3. Dihitung di payroll (multiplier weekend/holiday).
4. Laporan overtime Dashboard/Owner.

### 5.6 Payroll (Penggajian)
1. Admin run payroll (`Payroll`): `calculate_payroll_components`, `calculate_all_payroll`, `process_payroll_batch`.
2. Komponen: gaji pokok, lembur (multiplier), tunjangan (hazard/remote), potongan (BPJS, PPh21), net pay.
3. Review & export (`export_payroll`, `ExportPage`).
4. Worker lihat slip (`WorkerPayroll`, `CompensationIntel`).
5. Payslip PDF & storage (future).
6. Industri: insentif (`IncentiveCalc`).

### 5.7 Kinerja & KPI
1. Penetapan KPI/OKR (`Kpi`, `Okrs`).
2. Input performa kontinu (`ContinuousPerf`, `PerformanceNotes`).
3. Trend & analitik (`PerformanceTrend`).
4. Review 360 (`Review360`, `WorkerReview360`).
5. Penilaian final & succession (`SuccessionPlanning`, `TalentMarketPage`).
6. Dashboard: high/low performers, avg KPI.

### 5.8 Rekrutmen & Onboarding
1. Pipeline kanban (`PipelineKanban`), screening (`ScreeningPage`).
2. Dashboard rekrutmen (`RecruitmentDashboard`).
3. Onboarding workflow (`OnboardingWorkflow`): checklist, dokumen, task, progress.
4. Offboarding (`Offboarding`): checklist, final settlement, exit interview, revoke access.

### 5.9 Engagement & Governance
1. Forum diskusi, survei, ide/voice, whistleblowing (anonim).
2. Audit chain (hash-chain) — `AuditLog`, `AuditChainPage`.
3. Compliance: budget, headcount.
4. Feature flags (`FeatureFlagsPage`), settings per perusahaan.

### 5.10 Industri-Spesifik
- **Mining**: produksi harian, K3 (safety), JSA, alat berat, SIMPER (izin operasi alat), fatigue, prosedur darurat.
- **Estate**: manajemen blok, panen, irigasi, pembibitan, transport TBS, fasilitas, medical checkup.
- **Mill**: aset, boiler, breakdown, mesin press, packing, preventive maintenance, QC lab, shift.

### 5.11 Intelligence & Analytics
- Analytics dashboard: total workers, avg KPI, pending requests, high/low performers.
- Forecasting: turnover prediction, workforce simulation.
- AI Copilot (edge `ai-copilot`, DOMPurify, role isolation) — tanya-jawab data.
- Predictive analytics (future: flight risk, attrition, skill gap) — helper lama di-drop, dibangun dari nol.

---

## 6. Integrasi & Infrastruktur

- **Supabase**: DB (PostgreSQL), Auth, Storage, Realtime, Edge Functions.
- **Vercel**: frontend deploy.
- **Upstash Redis**: cache tier 3–5 (underutilized, belum di-invoke frontend).
- **pg_cron**: 5 job (cleanup sessions, rate-limits, OTP, attendance partitions, login attempts, audit log).
- **PWA**: `sw.js` v3, manifest, offline indicator (E2E belum live).
- **MCP/SSO**: future (Okta, Azure AD, Google Workspace).
- **Payroll export**: future (Xero, MYOB).

---

## 7. Keamanan (ringkas)

- RLS aktif di semua 202 tabel; 281 policy; 12 tabel belum FORCE RLS.
- Auth 3 layer (RoleGuard, page entry, DB authz).
- SECURITY DEFINER dengan `search_path` fix (0 violation).
- bcrypt password (`gen_salt('bf')` + `crypt()`), password tidak pernah echo.
- Audit chain hash (integrity).
- Rate limit login (lockout + cleanup cron).
- Anon/PUBLIC grants minimal (134, termasuk pgvector internal + pra-login RPC).
- Session v2: tanpa token app-level, `expires_at` wajib.
- Edge functions: OTP, worker-auth-sync, MFA TOTP, AI copilot.

---

## 8. Roadmap (ringkas)

### Phase 1 (3–6 bulan): Critical Foundation
Native mobile app, GPS geofencing attendance, auto-approval rules, bulk operations, payroll engine, payslip generation, shift swap, anonymous reporting.

### Phase 2 (6–12 bulan): High Value
Push notifications, team dashboard, performance grid UI, onboarding/offboarding workflow, SSO integration.

### Phase 3 (12–18 bulan): Competitive Edge
Predictive analytics, team chat, recognition system, LMS integration.

### Infra (OPEN_WORK)
Upstash Redis utilization, migrasi region ke Singapore, UI 14 kolom profil worker, PWA offline E2E, hardening CSP.

---

## 9. Metrik Sukses

- Mobile app adoption 80% dalam 3 bulan.
- Auto-approval mengurangi 60% approval manual.
- Payroll automation 80%.
- Payslip self-service 95%.
- Shift swap < 24 jam.
- Anonymous reporting 50% grievance.
- Flight risk prediction accuracy 80% (phase 3).
- NPS > 50.

---

## 10. Catatan Konvensi

- Update data karyawan **selalu ke `employees_core`** (base table); `employees_master` = view non-updatable (INSTEAD OF triggers).
- Kontrak sesi client v2 jangan diubah per-halaman (lapisan bersama).
- Setiap perubahan di Worker hampir selalu berdampak ke Admin, Dashboard, Owner (Golden Rules).
- Angka dokumen (tabel/fungsi/migrasi) diverifikasi oleh `tests/unit/doc-claims-vs-live.test.ts`; jangan mengarang angka.

---

*Dokumen ini adalah ringkasan core bisnis; detail teknis ada di `ARCHITECTURE.md`, roadmap di `ROADMAP.md`/`FuturePlans.md`.*