// ============================================================
// PerformanceTrend.tsx — #39 Performance Trend Tim (Chart.js)
// Menampilkan grafik KPI per periode untuk manager & worker
// ============================================================

import React, { useState, useEffect, useRef, useCallback } from 'react';
import { rpc, requireSession, isRpcError } from '@/lib/supabase-browser';
import {
  PageLayout, GlassCard, Badge, LoadingSpinner, EmptyState, StatItem
} from '@/lib/design-system';
import { useChart, CHART_DEFAULTS } from '@/lib/chart-config';

const COLORS = {
  blue: '#38bdf8',
  teal: '#2dd4bf',
  green: '#34d399',
  orange: '#fb923c',
  purple: '#a78bfa',
  red: '#f87171',
};

function toNumber(v: unknown): number | null {
  if (v === null || v === undefined || v === '') return null;
  const n = Number(v);
  return Number.isFinite(n) ? n : null;
}

function extractRows(res: unknown): any[] {
  if (isRpcError(res) || (res as any)?.ok === false) return [];
  if (Array.isArray(res)) return res;
  if (Array.isArray((res as any)?.data)) return (res as any).data;
  return [];
}

export default function PerformanceTrend() {
  const user = requireSession();
  const nrp = user.nrp;
  const role = user.role;
  const [loading, setLoading] = useState(true);
  const [perfData, setPerfData] = useState<any[]>([]);
  const [teamData, setTeamData] = useState<any[]>([]);
  const [error, setError] = useState<string | null>(null);

  // Chart refs
  const trendCanvas = useRef(null);
  const barCanvas = useRef(null);
  const radarCanvas = useRef(null);

  const fetchData = useCallback(async () => {
    setLoading(true);
    setError(null);
    try {
      if (role === 'manager') {
        const [perf, team] = await Promise.all([
          rpc('get_continuous_perf_team', { p_nrp: nrp }),
          rpc('get_team_data', { p_nrp: nrp }),
        ]);
        setPerfData(extractRows(perf));
        setTeamData(extractRows(team));
        const errMsg = [perf, team].find((x) => isRpcError(x) || (x as any)?.ok === false);
        if (errMsg) {
          setError((isRpcError(errMsg) ? errMsg.msg : (errMsg as any)?.msg) || 'Sebagian data performa belum tersedia.');
        }
      } else {
        const perf = await rpc('get_worker_kpi', { p_nrp: nrp });
        setPerfData(extractRows(perf));
        if (isRpcError(perf) || (perf as any)?.ok === false) {
          setError((isRpcError(perf) ? perf.msg : (perf as any)?.msg) || 'Gagal memuat data performa.');
        }
      }
    } catch (err) {
      setPerfData([]);
      setTeamData([]);
      setError(err instanceof Error ? err.message : 'Gagal memuat data performa.');
    }
    setLoading(false);
  }, [nrp, role]);

  useEffect(() => { fetchData(); }, [fetchData]);

  // ── CHART 1: Trend Line ──
  const trendData = React.useMemo(() => {
    if (!perfData.length) return null;
    const points = [...perfData]
      .map(d => ({ periode: d.periode || '-', score: toNumber(d.kpi_score ?? d.kpi_scor) }))
      .filter((p): p is { periode: string; score: number } => p.score !== null)
      .sort((a, b) => a.periode.localeCompare(b.periode));
    if (!points.length) return null;
    return { labels: points.map(p => p.periode), scores: points.map(p => p.score) };
  }, [perfData]);

  useChart(trendData ? (Chart) => ({
    type: 'line',
    data: {
      labels: trendData.labels,
      datasets: [{
        label: 'KPI Score',
        data: trendData.scores,
        borderColor: COLORS.teal,
        backgroundColor: COLORS.teal + '33',
        fill: true,
        tension: 0.4,
        pointRadius: 4,
        pointBackgroundColor: COLORS.teal,
      }],
    },
    options: {
      ...CHART_DEFAULTS,
      plugins: { ...CHART_DEFAULTS.plugins, title: { display: true, text: 'Tren KPI', color: '#fff' } },
      scales: {
        y: { ...CHART_DEFAULTS.scales?.y, min: 0, max: 100, title: { display: true, text: 'Score', color: '#94a3b8' } },
      },
    },
  }) : null, [trendData]);

  // ── CHART 2: Team Bar (manager only) ──
  const teamRows = React.useMemo(() => {
    return teamData
      .map(d => ({ label: d.nama || d.nrp || '-', score: toNumber(d.kpi_score ?? d.kpi_scor) }))
      .filter((d): d is { label: string; score: number } => d.score !== null);
  }, [teamData]);

  useChart(teamRows.length > 0 ? (Chart) => ({
    type: 'bar',
    data: {
      labels: teamRows.map(d => d.label),
      datasets: [{
        label: 'KPI Tim',
        data: teamRows.map(d => d.score),
        backgroundColor: teamRows.map((_, i) => [COLORS.teal, COLORS.blue, COLORS.green, COLORS.purple, COLORS.orange][i % 5] + '99'),
        borderRadius: 8,
      }],
    },
    options: {
      ...CHART_DEFAULTS,
      plugins: { ...CHART_DEFAULTS.plugins, title: { display: true, text: 'KPI per Anggota Tim', color: '#fff' } },
      scales: {
        y: { ...CHART_DEFAULTS.scales?.y, min: 0, max: 100 },
      },
    },
  }) : null, [teamRows]);

  // ── CHART 3: Radar (individual breakdown) ──
  const radarData = React.useMemo(() => {
    if (!perfData.length) return null;
    const latest = perfData[perfData.length - 1];
    const kpi = toNumber(latest?.kpi_score ?? latest?.kpi_scor);
    const hadir = toNumber(latest?.hadir);
    const totalHari = toNumber(latest?.total_hari);
    const tasks = toNumber(latest?.tasks_done);
    const engagement = toNumber(latest?.engagement);
    const learning = toNumber(latest?.learning_hours);
    const metrics = [
      { label: 'KPI Score', value: kpi },
      { label: 'Attendance', value: hadir !== null && totalHari !== null && totalHari > 0 ? Math.min(100, (hadir / totalHari) * 100) : null },
      { label: 'Tasks', value: tasks === null ? null : Math.min(100, (tasks / 15) * 100) },
      { label: 'Engagement', value: engagement === null ? null : Math.min(100, engagement) },
      { label: 'Learning', value: learning === null ? null : Math.min(100, (learning / 20) * 100) },
    ].filter((m): m is { label: string; value: number } => m.value !== null);
    if (!metrics.length) return null;
    return {
      labels: metrics.map(m => m.label),
      datasets: [{
        label: latest?.periode || 'Latest',
        data: metrics.map(m => m.value),
        backgroundColor: COLORS.teal + '33',
        borderColor: COLORS.teal,
        pointBackgroundColor: COLORS.teal,
      }],
    };
  }, [perfData]);

  useChart(radarData ? (Chart) => ({
    type: 'radar',
    data: radarData,
    options: {
      ...CHART_DEFAULTS,
      plugins: { ...CHART_DEFAULTS.plugins, title: { display: true, text: 'Breakdown Performa', color: '#fff' } },
      scales: {
        r: {
          min: 0, max: 100,
          grid: { color: 'rgba(255,255,255,0.1)' },
          ticks: { display: false },
          pointLabels: { color: '#94a3b8', font: { size: 10 } },
        },
      },
    },
  }) : null, [radarData]);

  if (loading) return <PageLayout backTo={role === 'manager' ? '/dashboard' : '/worker'} title="Performance Trend"><LoadingSpinner text="Memuat data performa..." /></PageLayout>;

  const latest = perfData.length > 0 ? perfData[perfData.length - 1] : null;
  const latestScore = latest ? toNumber(latest.kpi_score ?? latest.kpi_scor) : null;
  const latestHadir = latest ? toNumber(latest.hadir) : null;
  const latestTotalHari = latest ? toNumber(latest.total_hari) : null;
  const latestTasks = latest ? toNumber(latest.tasks_done) : null;

  return (
    <PageLayout backTo={role === 'manager' ? '/dashboard' : '/worker'} title="Performance Trend" subtitle={`${perfData.length} periode`}>
      {error && (
        <GlassCard className="p-3 mb-4 border border-red-500/30">
          <p className="text-xs text-red-300 mb-2">{error}</p>
          <button onClick={fetchData} className="px-3 py-1.5 rounded-lg text-xs font-semibold bg-red-500/20 text-red-300 hover:bg-red-500/30">
            Muat ulang
          </button>
        </GlassCard>
      )}

      {/* ── STAT CARDS ── */}
      <div className="grid grid-cols-2 md:grid-cols-4 gap-3 mb-6">
        <StatItem
          label="KPI Score"
          value={latestScore === null ? '-' : latestScore}
          max={latestScore === null ? undefined : 100}
          color={COLORS.teal}
          suffix={latestScore === null ? undefined : '%'}
        />
        <StatItem label="Attendance" value={`${latestHadir === null ? '-' : latestHadir}/${latestTotalHari === null ? '-' : latestTotalHari}`} color={COLORS.blue} />
        <StatItem label="Tasks Done" value={latestTasks === null ? '-' : latestTasks} max={latestTasks === null ? undefined : 15} color={COLORS.green} />
        <StatItem label="Periode" value={latest?.periode || '-'} color={COLORS.purple} />
      </div>

      {/* ── TREND CHART ── */}
      <GlassCard title="Tren KPI" icon="📈" accent="teal" className="mb-4">
        {trendData ? (
          <div className="h-64">
            <canvas ref={trendCanvas} />
          </div>
        ) : (
          <EmptyState icon="📊" title={error ? 'Tren KPI tidak dapat dimuat' : 'Belum ada skor KPI'} subtitle={error ? 'Coba muat ulang setelah koneksi stabil.' : 'Skor KPI per periode akan muncul di sini.'} />
        )}
      </GlassCard>

      {/* ── RADAR CHART ── */}
      <GlassCard title="Breakdown Performa" icon="🎯" accent="blue" className="mb-4">
        {radarData ? (
          <div className="h-64">
            <canvas ref={radarCanvas} />
          </div>
        ) : (
          <EmptyState icon="🎯" title="Breakdown performa belum lengkap" subtitle="Data kehadiran, tugas, engagement, atau learning belum tersedia." />
        )}
      </GlassCard>

      {/* ── TEAM BAR CHART (Manager only) ── */}
      {role === 'manager' && teamRows.length > 0 && (
        <GlassCard title="KPI Tim" icon="👥" accent="purple" className="mb-4">
          <div className="h-64">
            <canvas ref={barCanvas} />
          </div>
        </GlassCard>
      )}

      {/* ── HISTORY TABLE ── */}
      <GlassCard title="Riwayat Performa" icon="📋" accent="slate">
        <div className="space-y-2">
          {perfData.length === 0 ? (
            <EmptyState icon="📭" title={error ? 'Riwayat performa tidak dapat dimuat' : 'Tidak ada riwayat'} />
          ) : (
            [...perfData].reverse().map((item, i) => {
              const score = toNumber(item.kpi_score ?? item.kpi_scor);
              return (
                <div key={i} className="flex items-center justify-between p-3 bg-slate-900/40 rounded-xl border border-white/5">
                  <div>
                    <p className="text-xs font-bold text-white">{item.periode || '-'}</p>
                    <p className="text-[11px] text-slate-500">KPI: {score === null ? '-' : score}</p>
                  </div>
                  <Badge
                    status={score === null ? '-' : score >= 80 ? 'Excellent' : score >= 60 ? 'Good' : 'Needs Improvement'}
                    type={score === null ? 'info' : score >= 80 ? 'success' : score >= 60 ? 'warning' : 'danger'}
                  />
                </div>
              );
            })
          )}
        </div>
      </GlassCard>
    </PageLayout>
  );
}
