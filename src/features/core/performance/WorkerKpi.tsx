// WorkerKpi.tsx — Target & pencapaian performa karyawan
import { requireNrp, rpc, isRpcError } from '@/lib/supabase-browser';
import { useState, useEffect, useCallback } from 'react';
import { PageLayout, GlassCard, MetricCard, Badge, LoadingSpinner, EmptyState } from '@/lib/design-system';

interface KpiRow {
  periode?: string;
  kpi_score?: number | string | null;
  feedback?: unknown;
}

function toScore(v: unknown): number | null {
  if (v === null || v === undefined || v === '') return null;
  const n = Number(v);
  return Number.isFinite(n) ? n : null;
}

export default function WorkerKpi() {
  const [loading, setLoading] = useState(true);
  const [data, setData] = useState<KpiRow[]>([]);
  const [profile, setProfile] = useState<Record<string, unknown>>({});
  const [error, setError] = useState<string | null>(null);

  const nrp = requireNrp();

  const fetchData = useCallback(async () => {
    setLoading(true);
    setError(null);
    try {
      const [result, prof] = await Promise.all([
        rpc<{ ok?: boolean; data?: KpiRow[]; msg?: string }>('get_worker_kpi', { p_nrp: nrp }),
        rpc<{ ok?: boolean; data?: Record<string, unknown>; msg?: string }>('get_worker_profile', { p_nrp: nrp }),
      ]);
      if (isRpcError(result) || !result?.ok) {
        setData([]);
        setError((isRpcError(result) ? result.msg : result?.msg) || 'Gagal memuat data KPI.');
      } else {
        setData(Array.isArray(result.data) ? result.data : []);
      }
      if (!isRpcError(prof) && prof?.ok && prof.data) setProfile(prof.data);
    } catch (e) {
      setData([]);
      setError(e instanceof Error ? e.message : 'Gagal memuat data KPI.');
    }
    setLoading(false);
  // eslint-disable-next-line react-hooks/exhaustive-deps -- false positive on property `.data`
  }, [nrp]);

  useEffect(() => { fetchData(); }, [fetchData]);

  const latest = data.length > 0 ? data[0] : null;
  const scores = data.map(r => toScore(r.kpi_score)).filter((v): v is number => v !== null);
  const avgScore = scores.length > 0 ? (scores.reduce((s, v) => s + v, 0) / scores.length).toFixed(1) : null;
  const latestScore = latest ? toScore(latest.kpi_score) : null;

  const getScoreColor = (score: number): 'green' | 'teal' | 'orange' | 'red' => {
    if (score >= 80) return 'green';
    if (score >= 60) return 'teal';
    if (score >= 40) return 'orange';
    return 'red';
  };

  const getScoreLabel = (score: number) => {
    if (score >= 90) return '⭐ Sangat Baik';
    if (score >= 75) return '✅ Baik';
    if (score >= 60) return '⚠️ Cukup';
    return '❌ Perlu Perbaikan';
  };

  if (loading) return <PageLayout backTo="/worker" title="KPI Saya"><LoadingSpinner text="Memuat data KPI..." /></PageLayout>;

  return (
    <PageLayout backTo="/worker" title="📊 KPI Saya" subtitle={(profile.nama as string) || nrp}>
      {error && (
        <GlassCard className="p-3 mb-4 border border-red-500/30">
          <p className="text-xs text-red-300 mb-2">{error}</p>
          <button onClick={fetchData} className="px-3 py-1.5 rounded-lg text-xs font-semibold bg-red-500/20 text-red-300 hover:bg-red-500/30">
            Muat ulang
          </button>
        </GlassCard>
      )}

      <div className="grid grid-cols-2 gap-3 mb-6">
        <MetricCard
          icon="📊"
          value={avgScore === null ? '-' : avgScore}
          label="Rata-rata KPI"
          color={avgScore === null ? 'slate' : getScoreColor(Number(avgScore))}
        />
        <MetricCard icon="📅" value={data.length} label="Periode Tercatat" color="blue" />
      </div>

      {/* Latest Score Card */}
      {latest && (
        <GlassCard accent="blue" className="mb-6">
          <div className="text-center py-4">
            <p className="text-xs text-slate-400 mb-2">Skor Terakhir</p>
            <div className="text-6xl font-bold text-white mb-2">{latestScore === null ? '-' : latestScore}</div>
            <Badge
              status={latestScore === null ? 'Belum ada skor' : getScoreLabel(latestScore)}
              type={latestScore === null ? 'info' : getScoreColor(latestScore)}
            />
            <p className="text-xs text-slate-400 mt-2">{latest.periode || '-'}</p>
          </div>
        </GlassCard>
      )}

      {/* History */}
      <GlassCard accent="blue">
        <h3 className="text-sm font-bold text-white mb-3">📈 Riwayat KPI</h3>
        {data.length > 0 ? (
          <div className="space-y-2">
            {data.slice(0, 12).map((row, i) => {
              const score = toScore(row.kpi_score);
              return (
                <div key={i} className="flex items-center justify-between py-2 border-b border-white/5">
                  <div>
                    <p className="text-xs text-white">{row.periode || '-'}</p>
                    {typeof row.feedback === 'string' && row.feedback.trim() && <p className="text-[11px] text-slate-400 truncate">{row.feedback}</p>}
                  </div>
                  <Badge
                    status={score === null ? '-' : String(score)}
                    type={score === null ? 'info' : getScoreColor(score)}
                  />
                </div>
              );
            })}
          </div>
        ) : (
          <EmptyState
            title={error ? 'Data KPI tidak dapat dimuat' : 'Belum ada data KPI'}
            subtitle={error ? 'Coba muat ulang setelah koneksi stabil.' : 'KPI akan muncul setelah evaluasi periodik'}
            icon="📊"
          />
        )}
      </GlassCard>
    </PageLayout>
  );
}
