-- ============================================================
-- 379_emergency_procedures_data.sql
-- ============================================================
-- Description (tahap 2):
--   - Isi emergency_procedures (6 prosedur umum) dengan kontak layanan
--     darurat publik Indonesia (112/119/113), tanpa nomor internal fiktif.
--   - RPC get_emergency_procedures(): baca prosedur aktif, wajib login
--     (auth.uid() tidak null), ACL authenticated/service_role/postgres.
-- Rollback: supabase/migrations/rollback/379_rollback.sql
-- ============================================================

INSERT INTO public.emergency_procedures (code, title, category, severity, steps, contact, last_drill, is_active)
SELECT v.code, v.title, v.category, v.severity, v.steps, v.contact, NULL::date, TRUE
FROM (VALUES
  ('EP-001', 'Kebakaran Hutan', 'FIRE', 'CRITICAL',
   E'1. Evakuasi area ke titik kumpul (assembly point)\n2. Hubungi 112 / 113 (pemadam)\n3. Gunakan APAR hanya jika aman dan terlatih\n4. Laporkan ke HSE dan jangan menghalangi jalur evakuasi',
   '112 (darurat) / 113 (pemadam)'),
  ('EP-002', 'Kecelakaan Alat Berat', 'ACCIDENT', 'CRITICAL',
   E'1. Hentikan operasi alat dan pasang barrier\n2. Hubungi 112 / 119 (medis)\n3. Amankan lokasi, jangan pindahkan korban tanpa petugas\n4. Catat kejadian dan laporkan ke HSE',
   '112 (darurat) / 119 (medis)'),
  ('EP-003', 'Tumpahan Bahan Kimia', 'HAZMAT', 'HIGH',
   E'1. Evakuasi radius aman minimal 100 meter\n2. Hubungi 112 / tim HSE\n3. Jangan sentuh tanpa APD dan ikuti MSDS\n4. Cegah tumpahan masuk saluran air',
   '112 (darurat) / tim HSE'),
  ('EP-004', 'Gempa Bumi', 'NATURAL', 'HIGH',
   E'1. Drop, cover, hold di tempat aman\n2. Evakuasi setelah guncangan berhenti\n3. Berkumpul di assembly point dan lakukan roll call\n4. Periksa bahaya susulan sebelum masuk area kerja',
   '112 (darurat) / 119 (medis)'),
  ('EP-005', 'Banjir', 'NATURAL', 'MEDIUM',
   E'1. Pindahkan ke tempat tinggi dan jauhi area rendah\n2. Matikan listrik jika aman\n3. Hubungi 112 / tim evakuasi\n4. Jangan melintasi arus banjir',
   '112 (darurat)'),
  ('EP-006', 'Kecelakaan Kerja Ringan', 'ACCIDENT', 'MEDIUM',
   E'1. Berikan pertolongan pertama bila terlatih\n2. Catat kejadian di laporan insiden\n3. Laporkan ke HSE dan atasan shift\n4. Rujuk ke klinik jika perlu',
   '119 (medis) / tim HSE')
) AS v(code, title, category, severity, steps, contact)
WHERE NOT EXISTS (SELECT 1 FROM public.emergency_procedures e WHERE e.code = v.code);

CREATE OR REPLACE FUNCTION public.get_emergency_procedures()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
BEGIN
  IF auth.uid() IS NULL THEN
    RAISE EXCEPTION 'Akses ditolak.' USING ERRCODE = '42501';
  END IF;

  RETURN jsonb_build_object(
    'ok', TRUE,
    'data', COALESCE((
      SELECT jsonb_agg(jsonb_build_object(
        'id', ep.id, 'code', ep.code, 'title', ep.title,
        'category', ep.category, 'severity', ep.severity,
        'steps', ep.steps, 'contact', ep.contact,
        'last_drill', ep.last_drill, 'is_active', ep.is_active
      ) ORDER BY ep.code)
      FROM public.emergency_procedures ep
      WHERE ep.is_active = TRUE
    ), '[]'::jsonb)
  );
END;
$function$;

REVOKE ALL ON FUNCTION public.get_emergency_procedures() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_emergency_procedures() TO postgres, authenticated, service_role;

SELECT 1 AS migration_379_ok;
