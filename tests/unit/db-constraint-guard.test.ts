// @vitest-environment node
/**
 * db-constraint-guard.test.ts — P1-58-01 (Akar B: "test memeriksa properti,
 * bukan efek"; di sini: constraint yang hilang tanpa penjaga).
 *
 * SEJARAH:
 *   - Audit batch 06 menemukan 0 CHECK/UNIQUE di hr_payroll, hr_leave,
 *     hr_attendance (P1-27-01/02/03) dan belum ada test yang menjaganya.
 *   - 2026-12-28 migrasi 376 menambahkan constraint Fix #6 dan
 *     employees_core_email_unique sudah ada sejak migrasi 254 (P1-74-01).
 *   - Semua `it.todo` lama sudah menjadi test aktif yang membaca katalog
 *     pg_constraint DAN menguji efek penolakan di transaksi ROLLBACK.
 */
import { describe, it, expect } from 'vitest';
// Koneksi test memakai pool bersama dari `tests/helpers/db` (P2-F14-AS):
// pool singleton + timeout eksplisit, menggantikan pg.Client per-test yang
// membuat suite flaky saat paralel.
import { hasDb, inRolledBackTx, withDb } from '../helpers/db';

/** Ambil constraint CHECK/UNIQUE untuk satu tabel. */
async function constraintsFor(table: string) {
  return withDb(async (client) => {
    const r = await client.query<{ contype: string; conname: string; def: string }>(
      `select contype, conname, pg_get_constraintdef(c.oid) as def
         from pg_constraint c
        where c.connamespace = 'public'::regnamespace
          and c.conrelid = $1::regclass
          and c.contype in ('c','u')`,
      [table],
    );
    return r.rows;
  });
}

describe.skipIf(!hasDb())('P1-58-01: constraint yang ADA harus tetap ada', { timeout: 15000 }, () => {
  it('employees_core punya CHECK pada nik (format + not-null)', async () => {
    // Hilangnya dua CHECK ini berarti NIK boleh null/kosong — identitas karyawan
    // runtuh dan login berbasis NIK bisa menabrak data rusak.
    const rows = await constraintsFor('employees_core');
    const checks = rows.filter((r) => r.contype === 'c');
    expect(
      checks.map((c) => c.conname),
      'employees_core kehilangan CHECK constraint pada nik — tidak ada yang lagi ' +
        'menjaga NIK terisi & formatnya benar',
    ).toEqual(expect.arrayContaining(['employees_core_nik_format', 'employees_core_nik_not_null']));
  });

  it('employees_core.email punya UNIQUE (P1-74-01)', async () => {
    const rows = await constraintsFor('employees_core');
    const unique = rows.find((r) => r.contype === 'u' && r.conname === 'employees_core_email_unique');
    expect(
      unique,
      'employees_core_email_unique hilang — dua karyawan bisa punya email sama (P1-74-01 kembali).',
    ).toBeTruthy();
    expect(unique?.def).toMatch(/UNIQUE \(email\)/i);
  });
});

describe.skipIf(!hasDb())('P1-58-01: constraint Fix #6 harus ada dan menolak data salah', { timeout: 15000 }, () => {
  it('hr_payroll punya CHECK nominal valid (P1-27-01)', async () => {
    const rows = await constraintsFor('hr_payroll');
    const check = rows.find((r) => r.contype === 'c' && r.conname === 'hr_payroll_nominal_valid');
    expect(
      check,
      'hr_payroll kehilangan CHECK nominal — gaji negatif/1e20 bisa masuk database lagi.',
    ).toBeTruthy();
    expect(check?.def).toMatch(/base_salary/);
    expect(check?.def).toMatch(/net_salary/);
  });

  it('hr_payroll menolak nominal negatif dan 1e20', async () => {
    await inRolledBackTx(async (c) => {
      await expect(
        c.query(
          `insert into hr_payroll (nrp, periode, base_salary) values ('P1_27_01_NEG', '2099-01', -1)`,
        ),
      ).rejects.toMatchObject({ code: '23514' });
    });
    await inRolledBackTx(async (c) => {
      const huge = await c
        .query(
          `insert into hr_payroll (nrp, periode, base_salary) values ('P1_27_01_HUGE', '2099-01', 1e20)`,
        )
        .then(() => null)
        .catch((e: { code?: string }) => e);
      expect(huge, 'nominal 1e20 harus ditolak database').not.toBeNull();
      // 23514 = CHECK constraint; 22003 = numeric field overflow (kolom numeric(12,2)).
      expect(['23514', '22003']).toContain(huge?.code);
    });
  });

  it('hr_leave punya UNIQUE (nrp, tahun) (P1-27-02)', async () => {
    const rows = await constraintsFor('hr_leave');
    const unique = rows.find(
      (r) => r.contype === 'u' && r.conname === 'hr_leave_nrp_tahun_unique',
    );
    expect(
      unique,
      'hr_leave kehilangan UNIQUE (nrp, tahun) — kuota cuti bisa dobel (P1-27-02 kembali).',
    ).toBeTruthy();
    expect(unique?.def).toMatch(/UNIQUE \(nrp, tahun\)/i);
  });

  it('hr_leave menolak duplikat (nrp, tahun)', async () => {
    await inRolledBackTx(async (c) => {
      await c.query(`insert into hr_leave (nrp, tahun) values ('NRP002', 2099)`);
      await expect(
        c.query(`insert into hr_leave (nrp, tahun) values ('NRP002', 2099)`),
      ).rejects.toMatchObject({ code: '23505' });
    });
  });

  it('hr_attendance punya UNIQUE (nrp, date) (P1-27-03)', async () => {
    const rows = await constraintsFor('hr_attendance');
    const unique = rows.find(
      (r) => r.contype === 'u' && r.conname === 'hr_attendance_nrp_date_unique',
    );
    expect(
      unique,
      'hr_attendance kehilangan UNIQUE (nrp, date) — absensi dobel di hari sama bisa masuk lagi.',
    ).toBeTruthy();
    expect(unique?.def).toMatch(/UNIQUE \(nrp, "?date"?\)/i);
  });

  it('hr_attendance menolak duplikat (nrp, date)', async () => {
    await inRolledBackTx(async (c) => {
      await c.query(`insert into hr_attendance (nrp, "date") values ('NRP002', '2099-01-01')`);
      await expect(
        c.query(`insert into hr_attendance (nrp, "date") values ('NRP002', '2099-01-01')`),
      ).rejects.toMatchObject({ code: '23505' });
    });
  });
});
