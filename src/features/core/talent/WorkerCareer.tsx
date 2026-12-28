// WorkerCareer.tsx — Jalur karir & peluang karyawan
import { requireNrp } from '@/lib/supabase-browser';
import React, { useState, useEffect, useCallback } from 'react';
import { rpc } from '@/lib/supabase-browser';
import { PageLayout, GlassCard, MetricCard, Badge, LoadingSpinner, EmptyState } from '@/lib/design-system';

interface CareerSkill {
  skill?: string;
  level?: number;
  target_level?: number;
}

interface CareerPathLevel {
  level?: number;
  title?: string;
}

interface CareerData {
  ok?: boolean;
  msg?: string;
  current_position?: string;
  current_level?: number;
  next_level?: number;
  division?: string;
  business_unit?: string;
  skills?: CareerSkill[];
  recommendations?: string[];
  career_path?: CareerPathLevel[];
}

export default function WorkerCareer() {
  const [loading, setLoading] = useState(true);
  const [career, setCareer] = useState<CareerData | null>(null);

    const nrp = requireNrp();

  const fetchData = useCallback(async () => {
    setLoading(true);
    try {
      const result = await rpc('get_career_path', { p_nrp: nrp }) as CareerData | null;
      setCareer(result?.ok ? result : null);
    } catch (e) { }
    setLoading(false);
  }, [nrp]);

  useEffect(() => { fetchData(); }, [fetchData]);

  if (loading) return <PageLayout backTo="/worker" title="Karir"><LoadingSpinner text="Memuat career path..." /></PageLayout>;

  if (!career) {
    return (
      <PageLayout backTo="/worker" title="🚀 Karir Saya" subtitle="Jalur karir & peluang promosi">
        <EmptyState title="Belum ada data karir" subtitle="Career path akan muncul setelah penilaian" icon="🚀" />
      </PageLayout>
    );
  }

  const currentLevel = Number(career.current_level || 1);
  const levels = career.career_path && career.career_path.length > 0
    ? career.career_path
    : [
        { level: 1, title: 'Staff' },
        { level: 2, title: 'Senior Staff' },
        { level: 3, title: 'Supervisor' },
        { level: 4, title: 'Manager' },
        { level: 5, title: 'Director' },
      ];
  const skills = Array.isArray(career.skills) ? career.skills : [];
  const recommendations = Array.isArray(career.recommendations) ? career.recommendations : [];
  const nextLevel = Number(career.next_level || Math.min(currentLevel + 1, 5));

  return (
    <PageLayout backTo="/worker" title="🚀 Karir Saya" subtitle="Jalur karir & peluang promosi">
      {/* Career Progress */}
      <GlassCard accent="blue" className="mb-4">
        <div className="text-center py-4">
          <p className="text-xs text-slate-400 mb-2">Jalur Karir</p>
          <div className="flex items-center justify-center gap-2 mb-4">
            {levels.map((item, i) => {
              const lvl = Number(item.level || i + 1);
              const isActive = lvl <= currentLevel;
              const isCurrent = lvl === currentLevel;
              return (
                <div key={lvl} className="flex flex-col items-center">
                  <div className={`w-10 h-10 rounded-full flex items-center justify-center text-xs font-bold transition-all ${isCurrent ? 'bg-blue-700 text-white scale-110 ring-2 ring-blue-400' : isActive ? 'bg-teal-700 text-white' : 'bg-slate-700 text-slate-300'}`}>
                    L{lvl}
                  </div>
                  <span className="text-[11px] text-slate-400 mt-1">{item.title || '-'}</span>
                </div>
              );
            })}
          </div>
          <Badge status={`Level ${currentLevel}`} type="blue" />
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
            <p className="text-sm font-bold text-teal-400">Level {nextLevel}</p>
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
            {skills.map((row, i) => (
              <div key={i} className="flex items-center justify-between py-2 border-b border-white/5">
                <div>
                  <p className="text-xs font-semibold text-white">{row.skill || `Skill ${i + 1}`}</p>
                  <p className="text-[11px] text-slate-400">Level {row.level ?? 0} / Target {row.target_level ?? 0}</p>
                </div>
                <Badge status={Number(row.level || 0) >= Number(row.target_level || 0) ? 'Tercapai' : 'Perlu Tingkat'} type={Number(row.level || 0) >= Number(row.target_level || 0) ? 'success' : 'info'} />
              </div>
            ))}
          </div>
        ) : (
          <EmptyState title="Belum ada skill tercatat" subtitle="Skill akan muncul setelah penilaian" icon="🚀" />
        )}
      </GlassCard>
    </PageLayout>
  );
}
