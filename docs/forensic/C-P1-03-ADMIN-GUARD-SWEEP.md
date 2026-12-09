# C-P1-03 — Admin Guard Sweep (part A)

**Status:** IN-PROGRESS (phase 1: documentation + checklist).  
**Scope:** 38 admin routes (audit claim; live = 103 module_definitions dengan route_group='admin') + 61 RPC (audit claim) tanpa cek admin.  
**Tujuan:** centralized admin guard — setiap route admin dan RPC admin punya guard yang teruji.

## 1. Lapisan guard (3 layer, ARCHITECTURE §7.2)

1. Frontend route: `RoleGuard` / `AdminRoute` / `useAdminAuth` di komponen page.
2. Menu/route: `menu-builder` + `get_enabled_modules` (area filter).
3. DB: RPC admin memanggil `is_admin_or_owner()` atau `authz_check_admin(...)`; RLS policy gated.

## 2. Checklist per item

Untuk setiap route admin / RPC admin, verifikasi:

- [ ] Frontend: halaman memanggil `useAdminAuth()` atau dibungkus `RoleGuard` dengan permission yang sesuai.
- [ ] Frontend: bila non-admin, redirect ke `/` atau tampil "akses ditolak" (bukan crash).
- [ ] DB RPC: fungsi memanggil `is_admin_or_owner()` atau `authz_check_admin('<perm>')` di body.
- [ ] DB RPC: `REVOKE`/`GRANT` benar (authenticated boleh execute, anon tidak).
- [ ] Test: unit/component test yang membuktikan guard (RED sebelum fix, GREEN sesudah).
- [ ] Dampak lintas-page: worker → admin → dashboard → owner (G1).

## 3. Admin routes (live, route_group='admin')

Total: 103 (dari module_definitions, 2026-12-09). Daftar lengkap: `.agents/logs/admin-routes.json` (generated).  
Dikelompokkan per module_group:

- Core — People/Org: Employees, OrgChart, OrgSubtree, DivisionsManagement, MasterDataPage, RoleMatrixPage
- Core — HR: RequestsList, LeaveManagement, OvertimeManagement, Payroll, Timesheet*, ShiftSchedule, ApprovalCenter
- Talent & Performance: Kpi, IncentiveCalc, Okrs, LearningManagement, CertificationsPage, BadgesPage, TalentMarketPage, CareerPathPage, SuccessionPlanning, CareerDevelopment, AdminAttendance, PerformanceTrend, CompensationIntel, ContinuousPerf, TrainingForm, PerformanceNotes, Review360
- Assets: AssetManagement
- Engagement: SurveyPage, VoiceIdeasPage, WhistleblowingPage, ForumDiskusi
- Offboarding: Offboarding
- System: AuditLog, AuditChainPage, ExportPage, FeatureFlagsPage, Settings, ModuleManagement, Analytics, Integrations, WorkforceSimulation, TurnoverPrediction, ResetPassword, MfaSetup, WorkerChangePassword, RecruitmentDashboard, PipelineKanban, OnboardingWorkflow, ScreeningPage, ApprovalWorkflow, MultiStepRequest
- Planning: HeadcountPage, BudgetPage, ReferralPage
- Industry — Mill: BoilerMonitor, MesinPress, QcLab, PackingLog, PreventiveMaintenance, BreakdownLog, MillShiftSchedule, AssetManagement
- Industry — Mining: SimperPage, HeavyEquipment, FatigueMonitor, ProductionDaily, SafetyK3, EmergencyProcedures, JobSafetyAnalysis, MiningAdminDashboard
- Industry — Estate: HarvestRecord, BlockManagement, TransportTBS, NurseryPage, IrrigationPage, FacilityRequest, MedicalCheckup, EstateAdminDashboard

## 4. RPC admin tanpa guard

Audit claim: 61 RPC. Verifikasi live memerlukan query per modul.  
Daftar kandidat (admin-facing RPC): lihat `.agents/logs/admin-rpcs.json` (akan di-generate per batch).

## 5. Batch plan (per modul)

Setiap batch:
1. Pilih satu module group (mis. "Core — People").
2. RED: tulis guard test yang gagal pada tree saat ini.
3. Fix: tambah guard di frontend + (bila perlu) RPC + RLS.
4. GREEN: test hijau.
5. Commit + push + (bila frontend) deploy Vercel.
6. Tulis entri log di agentsLogs_YYYY-MM.md.

## 6. Status batch

| Batch | Modul | Status |
|---|---|---|
| 0 | Dokumentasi + checklist | ✅ DONE (file ini) |
| 1 | Planning (Headcount/Budget/Referral) | ✅ DONE (migrasi 295, guard test GREEN) |
| 2 | Assets (AssetManagement) | ✅ DONE (migrasi 296, guard test 4 GREEN) |
| 3 | Core People/Org (Employees/Divisions/MasterData/OrgChart/RoleMatrix) | ✅ DONE (migrasi 297, guard test 7 GREEN) |
| 4 | Core HR (Leave/Overtime/Payroll/Timesheet/ApprovalCenter) | ✅ DONE (no migration — 8 RPC sudah guarded; guard test 8 GREEN) |
| 5 | Talent & Performance (Kpi/OKR/Badges) | ✅ DONE (migrasi 298, guard test 7 GREEN) |
| 6 | Engagement (Surveys/Ideas) | ✅ DONE (no migration — 2 RPC sudah guarded; guard test 2 GREEN) |
| 7 | Offboarding (Exit/Settlements) | ✅ DONE (no migration — 2 RPC sudah guarded; guard test 2 GREEN) |
| 8 | System (Settings/Flags/Password) | ✅ DONE (migrasi 300, guard test 4 GREEN) |
| 9 | Industry (Mill/Mining/Estate) | ✅ DONE (migrasi 303 harden 2 soft → 42501; guard test 6 GREEN) |
| 10 | Admin Dashboards | ✅ DONE (migrasi 301 + 305, guard test 3 GREEN) |
| 11 | Misc (Webhooks/SSO/Budget/Audit/Export/OTP/Owner-admin-roles) | ✅ DONE (migrasi 306, guard tests 15 GREEN) |

### Keputusan soft-guarded RPCs (2026-12-09)
- `admin_get_facility_requests` → di-harden (migrasi 303, raise 42501). Frontend: FacilityRequest → `[]` pada deny.
- `get_industry_admin_stats` → di-harden (migrasi 303, raise 42501). Frontend: Mill/Mining/Estate Admin Dashboard → `{}` pada deny.
- `get_dashboard_stats` → **tetap auth-only** (by design; dipakai Dashboard semua user). Didokumentasikan via COMMENT (migrasi 305). Tidak di-harden.

## 7. Guard test pattern (contoh)

```ts
// tests/component/admin-guard-<module>.test.tsx
import { render } from '@testing-library/react';
import { describe, it, expect, vi } from 'vitest';

describe('admin guard — <Module>', () => {
  it('non-admin redirect / ditolak', () => {
    // mock session non-admin, assert redirect atau pesan akses ditolak
  });
  it('admin render OK', () => {
    // mock session admin, assert render
  });
});
```

## 8. Catatan

- Batch 1 dan seterusnya dilakukan per modul, satu per satu, dengan approval user per batch.
- Full sweep (semua 103 route + 61 RPC) tidak realistis dalam satu sesi; lakukan bertahap.
- Item ini (C-P1-03 A) tetap OPEN sampai semua batch selesai.
