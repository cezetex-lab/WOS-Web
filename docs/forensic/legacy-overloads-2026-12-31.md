# Inventaris legacy overloads (2026-12-31)

> Probe read-only live: `pg_proc` di schema `public`, grup `proname` dengan >1 signature.
> Angka di dokumen terjaga (`FuturePlans.md` §1.3 & `ARCHITECTURE.md` §7.4): **18 grup overload**.

## Hasil

Dari **18** grup overload di live:

| Kategori | Jumlah grup | Nama | Tindakan |
|---|---|---|---|
| Ekstensi `pgvector` | 14 | `array_to_halfvec`, `array_to_sparsevec`, `array_to_vector`, `avg`, `binary_quantize`, `cosine_distance`, `inner_product`, `l1_distance`, `l2_distance`, `l2_norm`, `l2_normalize`, `subvector`, `sum`, `vector_dims` | **Jangan di-DROP** — milik ekstensi, bukan kode proyek |
| Overload proyek yang dipakai UI | 4 | `create_task` (2 sig), `get_overtime_data` (2 sig), `get_worker_requests` (2 sig), `update_task_status` (2 sig) | Dipertahankan; semua `auth_exec=true` dan dirujuk `src/` (`TaskBoard.tsx`, `DetailPageFactory.tsx`, `RequestsList.tsx`, `WorkerLeave.tsx`, `ApprovalCenter.tsx`, `ApprovalWorkflow.tsx`, `supabase-rpc.ts`) |

Nama lama `_legacy_*` / `*_legacy_*` tersisa **2**:

| Fungsi | Signature | auth_exec | Rujukan repo |
|---|---|---|---|
| `_legacy_get_estate_blocks_paged` | `(p_page integer, p_limit integer)` | true | 0 |
| `get_enabled_modules_legacy_noarg` | `()` | true | 0 |

## Keputusan (2026-12-31)

- Tidak ada DROP dilakukan. 14 grup `pgvector` bukan objek proyek; 4 grup proyek masih dipakai.
- 2 fungsi `_legacy_*` tidak punya rujukan di repo, tetapi berstatus `auth_exec=true` (perlu
  dicabut/di-DROP). Sesuai §0.17, DROP menunggu dry-run + persetujuan user.
