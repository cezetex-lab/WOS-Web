// ProductionDaily.tsx — Mining Daily Production Tracking
import { useState, useEffect, useCallback } from 'react';
import { rpc, isRpcError } from '@/lib/supabase-browser';
import { GlassCard, LoadingSpinner, EmptyState } from '@/lib/design-system';

interface ProductionRow {
  zone?: string;
  product?: string;
  target?: number | string | null;
  actual?: number | string | null;
  unit?: string | null;
  operator_count?: number | string | null;
}

function toNumber(v: unknown): number | null {
  if (v === null || v === undefined || v === '') return null;
  const n = Number(v);
  return Number.isFinite(n) ? n : null;
}

export default function ProductionDaily() {
  const [loading, setLoading] = useState(true);
  const [data, setData] = useState<ProductionRow[]>([]);
  const [summary, setSummary] = useState<Record<string, unknown> | null>(null);
  const [error, setError] = useState<string | null>(null);

  const loadData = useCallback(async () => {
    setLoading(true);
    setError(null);
    try {
      // get_production_daily(p_nrp text) wajib parameter; p_nrp tidak dipakai di query.
      const r = await rpc<{ ok?: boolean; data?: ProductionRow[]; summary?: Record<string, unknown>; msg?: string }>('get_production_daily', { p_nrp: null });
      if (isRpcError(r) || !r?.ok) {
        setData([]);
        setSummary(null);
        setError((isRpcError(r) ? r.msg : r?.msg) || 'Gagal memuat data produksi.');
      } else {
        const rows = Array.isArray(r.data) ? r.data : [];
        setData(rows);
        if (r.summary && typeof r.summary === 'object') {
          setSummary(r.summary);
        } else if (rows.length > 0) {
          const targets = rows.map(d => toNumber(d.target)).filter((v): v is number => v !== null);
          const actuals = rows.map(d => toNumber(d.actual)).filter((v): v is number => v !== null);
          const totalTarget = targets.length > 0 ? targets.reduce((s, v) => s + v, 0) : null;
          const totalActual = actuals.length > 0 ? actuals.reduce((s, v) => s + v, 0) : null;
          setSummary({
            total_target: totalTarget,
            total_actual: totalActual,
            efficiency: totalTarget !== null && totalActual !== null && totalTarget > 0 ? Math.round((totalActual / totalTarget) * 100) : null,
            active_zones: rows.length,
          });
        } else {
          setSummary(null);
        }
      }
    } catch (e) {
      setData([]);
      setSummary(null);
      setError(e instanceof Error ? e.message : 'Gagal memuat data produksi.');
    }
    setLoading(false);
  // eslint-disable-next-line react-hooks/exhaustive-deps -- false positive on property `.data`/`.summary`
  }, []);

  useEffect(() => { loadData(); }, [loadData]);

  if (loading) return <div className="min-h-screen bg-gradient-to-b from-slate-900 via-slate-800 to-slate-900 flex items-center justify-center"><LoadingSpinner text="Memuat produksi..." /></div>;

  const totalActual = summary ? toNumber(summary.total_actual) : null;
  const efficiency = summary ? toNumber(summary.efficiency) : null;

  return (
    <div className="min-h-screen bg-gradient-to-b from-slate-900 via-slate-800 to-slate-900 pb-24">
      <div className="max-w-7xl mx-auto px-4 py-4">
        <h1 className="text-xl font-bold text-white mb-1">🪨 Produksi Harian</h1>
        <p className="text-xs text-slate-400 mb-4">Target vs Aktual tonase per zona</p>

        {error && (
          <GlassCard className="p-3 mb-4 border border-red-500/30">
            <p className="text-xs text-red-300 mb-2">{error}</p>
            <button onClick={loadData} className="px-3 py-1.5 rounded-lg text-xs font-semibold bg-red-500/20 text-red-300 hover:bg-red-500/30">
              Muat ulang
            </button>
          </GlassCard>
        )}

        {summary && (
          <div className="grid grid-cols-2 gap-2 mb-4">
            <GlassCard className="p-3"><div className="text-lg font-bold text-white">{totalActual === null ? '-' : `${totalActual.toLocaleString('id-ID')} ton`}</div><div className="text-[11px] text-slate-400">Produksi Hari Ini</div></GlassCard>
            <GlassCard className="p-3"><div className={`text-lg font-bold ${efficiency === null ? 'text-slate-400' : efficiency >= 100 ? 'text-emerald-400' : 'text-amber-400'}`}>{efficiency === null ? '-' : `${efficiency}%`}</div><div className="text-[11px] text-slate-400">Efisiensi</div></GlassCard>
          </div>
        )}

        {data.length === 0 ? (
          <EmptyState
            icon="🪨"
            title={error ? 'Data produksi tidak dapat dimuat' : 'Belum ada data produksi hari ini'}
            subtitle={error ? 'Coba muat ulang setelah koneksi stabil.' : 'Data target dan aktual akan muncul setelah dicatat.'}
          />
        ) : (
          <div className="space-y-2">
            {data.map((d, i) => {
              const target = toNumber(d.target);
              const actual = toNumber(d.actual);
              const pct = target !== null && actual !== null && target > 0 ? Math.round((actual / target) * 100) : null;
              const unit = d.unit || '';
              return (
                <GlassCard key={i} className="p-3">
                  <div className="flex items-center justify-between mb-2">
                    <span className="text-sm font-bold text-white">{d.zone || '-'}</span>
                    <span className={`text-xs font-bold ${pct === null ? 'text-slate-400' : pct >= 100 ? 'text-emerald-400' : pct >= 90 ? 'text-amber-400' : 'text-red-400'}`}>{pct === null ? '-' : `${pct}%`}</span>
                  </div>
                  <div className="w-full bg-slate-700 rounded-full h-2 mb-2">
                    <div className={`h-2 rounded-full ${pct === null ? 'bg-slate-500' : pct >= 100 ? 'bg-emerald-500' : pct >= 90 ? 'bg-amber-500' : 'bg-red-500'}`} style={{ width: `${pct === null ? 0 : Math.min(pct, 100)}%` }} />
                  </div>
                  <div className="flex justify-between text-[11px] text-slate-400">
                    <span>Target: {target === null ? '-' : `${target.toLocaleString('id-ID')} ${unit}`}</span>
                    <span>Actual: {actual === null ? '-' : `${actual.toLocaleString('id-ID')} ${unit}`}</span>
                    <span>👷 {d.operator_count ?? '-'}</span>
                  </div>
                </GlassCard>
              );
            })}
          </div>
        )}
      </div>
    </div>
  );
}
