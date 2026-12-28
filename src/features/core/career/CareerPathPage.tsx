// CareerPathPage.tsx — Jalur karir & promosi (admin, per NRP)
import React, { useState, useEffect, useCallback } from 'react';
import { rpc, isRpcError, getSession } from '@/lib/supabase-browser';
import { PageLayout, GlassCard, DataTable, Badge, LoadingSpinner, EmptyState, Input, Button } from '@/lib/design-system';
import useAdminAuth from '@/hooks/useAdminAuth';

interface CareerSkill {
  skill?: string;
  level?: number | string | null;
  target_level?: number | string | null;
}

interface CareerData {
  ok?: boolean;
  msg?: string;
  current_position?: string;
  current_level?: number | string;
  next_level?: number | string;
  division?: string;
  business_unit?: string;
  skills?: CareerSkill[];
  recommendations?: string[];
  career_path?: { level?: number | string; title?: string }[];
}

function toNumber(v: unknown): number | null {
  if (v === null || v === undefined || v === '') return null;
  const n = Number(v);
  return Number.isFinite(n) ? n : null;
}

export default function CareerPathPage() {
  useAdminAuth(["admin_pusat", "admin_hrd"]);
  const initialNrp = getSession()?.nrp ?? '';
  const [inputNrp, setInputNrp] = useState(initialNrp);
  const [selectedNrp, setSelectedNrp] = useState(initialNrp);
  const [loading, setLoading] = useState(Boolean(initialNrp));
  const [data, setData] = useState<CareerData | null>(null);
  const [error, setError] = useState<string | null>(null);

  const loadCareer = useCallback(async (nrp: string) => {
    const target = nrp.trim();
    if (!target) {
      setData(null);
      setError('Masukkan NRP karyawan terlebih dahulu.');
      setLoading(false);
      return;
    }
    setLoading(true);
    setError(null);
    try {
      // get_career_path(p_nrp text) mengembalikan SATU objek untuk satu karyawan.
      const result = await rpc<CareerData>('get_career_path', { p_nrp: target });
      if (isRpcError(result) || !result?.ok) {
        setData(null);
        setError((isRpcError(result) ? result.msg : result?.msg) || 'Gagal memuat data career path.');
      } else {
        setData(result);
      }
    } catch (e) {
      setData(null);
      setError(e instanceof Error ? e.message : 'Gagal memuat data career path.');
    }
    setLoading(false);
  }, []);

  useEffect(() => {
    if (initialNrp) loadCareer(initialNrp);
  }, [initialNrp, loadCareer]);

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    setSelectedNrp(inputNrp.trim());
    loadCareer(inputNrp);
  };

  const currentLevel = toNumber(data?.current_level);
  const nextLevel = toNumber(data?.next_level);
  const levels = Array.isArray(data?.career_path) ? data.career_path : [];
  const recommendations = Array.isArray(data?.recommendations) ? data.recommendations : [];
  const skillRows = (Array.isArray(data?.skills) ? data.skills : []).map((s, i) => {
    const level = toNumber(s.level);
    const target = toNumber(s.target_level);
    const gap = level !== null && target !== null ? Math.max(0, target - level) : null;
    return {
      key: i,
      skill: s.skill || '-',
      level: level === null ? '-' : level,
      target_level: target === null ? '-' : target,
      gap: gap === null ? '-' : gap,
    };
  });

  const columns = [
    { key: 'skill', label: 'Skill', render: (v: unknown) => <span className="text-xs font-semibold text-white">{String(v ?? '-')}</span> },
    { key: 'level', label: 'Level', render: (v: unknown) => <Badge status={`Level ${v ?? '-'}`} type="info" /> },
    { key: 'target_level', label: 'Target Level', render: (v: unknown) => <Badge status={`Level ${v ?? '-'}`} type="info" /> },
    { key: 'gap', label: 'Gap', render: (v: unknown) => <Badge status={v === 0 || v === '-' ? '-' : `Kurang ${v}`} type={v === 0 ? 'success' : 'info'} /> },
  ];

  return (
    <PageLayout backTo="/admin" title="🧭 Career Path" subtitle={selectedNrp ? `NRP ${selectedNrp}` : 'Pilih karyawan'}>
      <GlassCard accent="blue" className="mb-4">
        <form onSubmit={handleSubmit} className="flex flex-col md:flex-row gap-2 md:items-end">
          <div className="flex-1">
            <Input label="NRP Karyawan" value={inputNrp} onChange={setInputNrp} placeholder="Contoh: NRP002" icon="🔍" />
          </div>
          <Button type="submit" color="blue" disabled={loading}>Tampilkan</Button>
        </form>
      </GlassCard>

      {error && (
        <GlassCard className="p-3 mb-4 border border-red-500/30">
          <p className="text-xs text-red-300 mb-2">{error}</p>
          {selectedNrp && (
            <button onClick={() => loadCareer(selectedNrp)} className="px-3 py-1.5 rounded-lg text-xs font-semibold bg-red-500/20 text-red-300 hover:bg-red-500/30">
              Muat ulang
            </button>
          )}
        </GlassCard>
      )}

      {loading ? (
        <GlassCard><LoadingSpinner text="Memuat career path..." /></GlassCard>
      ) : !data ? (
        <EmptyState
          icon="🧭"
          title={error ? 'Data career path tidak dapat dimuat' : 'Pilih NRP karyawan'}
          subtitle={error ? 'Periksa NRP lalu coba lagi.' : 'Masukkan NRP untuk melihat jalur karir karyawan.'}
        />
      ) : (
        <>
          <div className="grid grid-cols-2 md:grid-cols-4 gap-3 mb-4">
            <GlassCard className="p-3"><p className="text-[11px] text-slate-400">Posisi Saat Ini</p><p className="text-sm font-bold text-white">{data.current_position || '-'}</p></GlassCard>
            <GlassCard className="p-3"><p className="text-[11px] text-slate-400">Level Saat Ini</p><p className="text-sm font-bold text-blue-300">{currentLevel === null ? '-' : `Level ${currentLevel}`}</p></GlassCard>
            <GlassCard className="p-3"><p className="text-[11px] text-slate-400">Level Berikutnya</p><p className="text-sm font-bold text-teal-300">{nextLevel === null ? '-' : `Level ${nextLevel}`}</p></GlassCard>
            <GlassCard className="p-3"><p className="text-[11px] text-slate-400">Unit / Divisi</p><p className="text-sm font-bold text-white">{data.business_unit || '-'} · {data.division || '-'}</p></GlassCard>
          </div>

          {levels.length > 0 && (
            <GlassCard accent="teal" className="p-3 mb-4">
              <h3 className="text-sm font-bold text-white mb-2">🎯 Jalur Karir</h3>
              <div className="flex flex-wrap gap-2">
                {levels.map((item, i) => {
                  const lvl = toNumber(item.level) ?? i + 1;
                  const isActive = currentLevel !== null && lvl <= currentLevel;
                  return (
                    <Badge key={`${lvl}-${i}`} status={`L${lvl} ${item.title || '-'}`} type={isActive ? 'success' : 'info'} />
                  );
                })}
              </div>
            </GlassCard>
          )}

          <GlassCard accent="blue" className="mb-4">
            <h3 className="text-sm font-bold text-white mb-3">🎯 Skills & Kompetensi</h3>
            <DataTable columns={columns} data={skillRows} searchPlaceholder="Cari skill..." emptyMessage="Belum ada skill untuk NRP ini" />
          </GlassCard>

          {recommendations.length > 0 && (
            <GlassCard accent="slate" className="p-3">
              <h3 className="text-sm font-bold text-white mb-2">📚 Rekomendasi Pelatihan</h3>
              <div className="space-y-1">
                {recommendations.map((rec, i) => (
                  <p key={i} className="text-xs text-slate-300">• {rec}</p>
                ))}
              </div>
            </GlassCard>
          )}
        </>
      )}
    </PageLayout>
  );
}
