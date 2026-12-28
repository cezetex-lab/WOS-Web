// WorkerCareer.tsx — Jalur karir & peluang karyawan
import { requireNrp, rpc, isRpcError } from '@/lib/supabase-browser';
import { useState, useEffect, useCallback } from 'react';
import { PageLayout, GlassCard, MetricCard, Badge, LoadingSpinner, EmptyState } from '@/lib/design-system';

interface CareerSkill {
  skill?: string;
  level?: number | string | null;
  target_level?: number | string | null;
}

interface CareerPathLevel {
  level?: number | string;
  title?: string;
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
  career_path?: CareerPathLevel[];
}

function toNumber(v: unknown): number | null {
  if (v === null || v === undefined || v === '') return null;
  const n = Number(v);
  return Number.isFinite(n) ? n : null;
}

export default function WorkerCareer() {
  const [loading, setLoading] = useState(true);
  const [career, setCareer] = useState<CareerData | null>(null);
  const [error, setError] = useState<string | null>(null);

  const nrp = requireNrp();

  const fetchData = useCallback(async () => {
    setLoading(true);
    setError(null);
    try {
      const result = await rpc<CareerData>('get_career_path', { p_nrp: nrp });
      if (isRpcError(result) || !result?.ok) {
        setCareer(null);
        setError((isRpcError(result) ? result.msg : result?.msg) || 'Gagal memuat data karir.');
      } else {
        setCareer(result);
      }
    } catch (e) {
      setCareer(null);
      setError(e instanceof Error ? e.message : 'Gagal memuat data karir.');
    }
    setLoading(false);
  }, [nrp]);

  useEffect(() => { fetchData(); }, [fetchData]);

  if (loading) return <PageLayout backTo="/worker" title="Karir"><LoadingSpinner text="Memuat career path..." /></PageLayout>;

  if (error || !career) {
    return (
      <PageLayout backTo="/worker" title="🚀 Karir Saya" subtitle="Jalur karir & peluang promosi">
        {error && (
          <GlassCard className="p-3 mb-4 border border-red-500/30">
            <p className="text-xs text-red-300 mb-2">{error}</p>
            <button onClick={fetchData} className="px-3 py-1.5 rounded-lg text-xs font-semibold bg-red-500/20 text-red-300 hover:bg-red-500/30">
              Muat ulang
            </button>
          </GlassCard>
        )}
        <EmptyState
          title={error ? 'Data karir tidak dapat dimuat' : 'Belum ada data karir'}
          subtitle={error ? 'Coba muat ulang setelah koneksi stabil.' : 'Career path akan muncul setelah penilaian'}
          icon="🚀"
        />
      </PageLayout>
    );
  }

  const currentLevel = toNumber(career.current_level);
  const nextLevel = toNumber(career.next_level);
  const levels = Array.isArray(career.career_path) ? career.career_path : [];
  const skills = Array.isArray(career.skills) ? career.skills : [];
  const recommendations = Array.isArray(career.recommendations) ? career.recommendations : [];

  return (
    <PageLayout backTo="/worker" title="🚀 Karir Saya" subtitle="Jalur karir & peluang promosi">
      {/* Career Progress */}
      <GlassCard accent="blue" className="mb-4">
        <div className="text-center py-4">
          <p className="text-xs text-slate-400 mb-2">Jalur Karir</p>
          {levels.length > 0 ? (
            <div className="flex items-center justify-center gap-2 mb-4">
              {levels.map((item, i) => {
                const lvl = toNumber(item.level) ?? i + 1;
                const isActive = currentLevel !== null && lvl <= currentLevel;
                const isCurrent = currentLevel !== null && lvl === currentLevel;
                return (
                  <div key={`${lvl}-${i}`} className="flex flex-col items-center">
                    <div className={`w-10 h-10 rounded-full flex items-center justify-center text-xs font-bold transition-all ${isCurrent ? 'bg-blue-700 text-white scale-110 ring-2 ring-blue-400' : isActive ? 'bg-teal-700 text-white' : 'bg-slate-700 text-slate-300'}`}>
                      L{lvl}
                    </div>
                    <span className="text-[11px] text-slate-400 mt-1">{item.title || '-'}</span>
                  </div>
                );
              })}
            </div>
          ) : (
            <p className="text-xs text-slate-400 mb-4">Jalur karir belum tersedia.</p>
          )}
          <Badge status={currentLevel === null ? 'Level -' : `Level ${currentLevel}`} type="blue" />
        </div>
      </GlassCard>

      {/* Current & Target */}
      <GlassCard accent="teal" className="mb-4">
        <h3 className="text-sm font-bold text-white mb-2">🎯 Posisi & Target</h3>
        <div className="grid grid-cols-2 gap-3 text-xs">
          <div>
            <p className="text-slate-400">Posisi Saat Ini</p>
            <p className="text-sm font-bold text-white">{career.current_position || '-'}</p>
            <p className="text-[11px] text-slate-500">{career.division || '-'} • {career.business_unit || '-'}</p>
          </div>
          <div>
            <p className="text-slate-400">Level Berikutnya</p>
            <p className="text-sm font-bold text-teal-400">{nextLevel === null ? '-' : `Level ${nextLevel}`}</p>
          </div>
        </div>
      </GlassCard>

      {recommendations.length > 0 && (
        <GlassCard accent="blue" className="mb-4">
          <h3 className="text-sm font-bold text-white mb-3">📚 Rekomendasi Pelatihan</h3>
          <div className="space-y-1">
            {recommendations.map((rec, i) => (
              <p key={i} className="text-xs text-slate-300">• {rec}</p>
            ))}
          </div>
        </GlassCard>
      )}

      {skills.length > 0 && (
        <MetricCard icon="🎯" value={skills.length} label="Skill Tercatat" color="teal" />
      )}

      {/* Skills */}
      <GlassCard accent="blue">
        <h3 className="text-sm font-bold text-white mb-3">🎯 Skills & Kompetensi</h3>
        {skills.length > 0 ? (
          <div className="space-y-2">
            {skills.map((row, i) => {
              const level = toNumber(row.level);
              const target = toNumber(row.target_level);
              const achieved = level !== null && target !== null && level >= target;
              const complete = level !== null && target !== null;
              return (
                <div key={i} className="flex items-center justify-between py-2 border-b border-white/5">
                  <div>
                    <p className="text-xs font-semibold text-white">{row.skill || '-'}</p>
                    <p className="text-[11px] text-slate-400">Level {level === null ? '-' : level} / Target {target === null ? '-' : target}</p>
                  </div>
                  {complete ? (
                    <Badge status={achieved ? 'Tercapai' : 'Perlu Tingkat'} type={achieved ? 'success' : 'info'} />
                  ) : (
                    <Badge status="Data belum lengkap" type="info" />
                  )}
                </div>
              );
            })}
          </div>
        ) : (
          <EmptyState title="Belum ada skill tercatat" subtitle="Skill akan muncul setelah penilaian" icon="🚀" />
        )}
      </GlassCard>
    </PageLayout>
  );
}
