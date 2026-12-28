// FatigueMonitor.tsx — Mining Fatigue Monitoring
import { useState, useEffect, useCallback } from 'react';
import { rpc, isRpcError } from '@/lib/supabase-browser';
import { GlassCard, Badge, LoadingSpinner, EmptyState } from '@/lib/design-system';

interface FatigueRow {
  nrp?: string | null;
  name?: string | null;
  shift?: string | null;
  hours_worked?: number | string | null;
  hours_rest?: number | string | null;
  fatigue_level?: string | null;
  status?: string | null;
  last_check?: string | null;
}

function toNumber(v: unknown): number | null {
  if (v === null || v === undefined || v === '') return null;
  const n = Number(v);
  return Number.isFinite(n) ? n : null;
}

export default function FatigueMonitor() {
  const [loading, setLoading] = useState(true);
  const [workers, setWorkers] = useState<FatigueRow[]>([]);
  const [error, setError] = useState<string | null>(null);

  const loadData = useCallback(async () => {
    setLoading(true);
    setError(null);
    try {
      const r = await rpc<{ ok?: boolean; data?: FatigueRow[]; msg?: string }>('get_fatigue_data', { p_nrp: null });
      if (isRpcError(r) || !r?.ok) {
        setWorkers([]);
        setError((isRpcError(r) ? r.msg : r?.msg) || 'Gagal memuat data fatigue.');
      } else {
        setWorkers(Array.isArray(r.data) ? r.data : []);
      }
    } catch (e) {
      setWorkers([]);
      setError(e instanceof Error ? e.message : 'Gagal memuat data fatigue.');
    }
    setLoading(false);
  }, []);

  useEffect(() => { loadData(); }, [loadData]);

  if (loading) return <div className="min-h-screen bg-gradient-to-b from-slate-900 via-slate-800 to-slate-900 flex items-center justify-center"><LoadingSpinner text="Memuat fatigue data..." /></div>;

  const low = workers.filter(w => w.fatigue_level === 'LOW').length;
  const med = workers.filter(w => w.fatigue_level === 'MEDIUM').length;
  const high = workers.filter(w => w.fatigue_level === 'HIGH').length;
  const fatigueColor: Record<string, string> = { LOW: 'success', MEDIUM: 'warning', HIGH: 'danger' };

  return (
    <div className="min-h-screen bg-gradient-to-b from-slate-900 via-slate-800 to-slate-900 pb-24">
      <div className="max-w-7xl mx-auto px-4 py-4">
        <h1 className="text-xl font-bold text-white mb-1">⚠️ Fatigue Monitor</h1>
        <p className="text-xs text-slate-400 mb-4">Tracking kelelahan kerja operator tambang</p>

        {error && (
          <GlassCard className="p-3 mb-4 border border-red-500/30">
            <p className="text-xs text-red-300 mb-2">{error}</p>
            <button onClick={loadData} className="px-3 py-1.5 rounded-lg text-xs font-semibold bg-red-500/20 text-red-300 hover:bg-red-500/30">
              Muat ulang
            </button>
          </GlassCard>
        )}

        {(!error || workers.length > 0) && (
          <div className="grid grid-cols-3 gap-2 mb-4">
            <GlassCard className="text-center p-3"><div className="text-2xl font-bold text-emerald-400">{low}</div><div className="text-[11px] text-slate-400">🟢 Fit</div></GlassCard>
            <GlassCard className="text-center p-3"><div className="text-2xl font-bold text-amber-400">{med}</div><div className="text-[11px] text-slate-400">🟡 Caution</div></GlassCard>
            <GlassCard className="text-center p-3"><div className="text-2xl font-bold text-red-400">{high}</div><div className="text-[11px] text-slate-400">🔴 Rest Required</div></GlassCard>
          </div>
        )}

        {workers.length === 0 ? (
          <EmptyState
            icon="⚠️"
            title={error ? 'Data fatigue tidak dapat dimuat' : 'Belum ada data fatigue'}
            subtitle={error ? 'Coba muat ulang setelah koneksi stabil.' : 'Hasil pemantauan kelelahan akan muncul di sini.'}
          />
        ) : (
          <div className="space-y-2">
            {workers.map((w, i) => {
              const hoursWorked = toNumber(w.hours_worked);
              const hoursRest = toNumber(w.hours_rest);
              return (
                <GlassCard key={i} className="p-3">
                  <div className="flex items-center justify-between mb-2">
                    <div className="flex items-center gap-2">
                      <div className="w-8 h-8 rounded-full bg-slate-700 flex items-center justify-center text-xs font-bold text-white">{w.name?.charAt(0) || '-'}</div>
                      <div>
                        <div className="text-sm font-semibold text-white">{w.name || '-'}</div>
                        <div className="text-[11px] text-slate-500">{w.nrp || '-'} • Shift {w.shift || '-'}</div>
                      </div>
                    </div>
                    <Badge status={w.status || '-'} type={fatigueColor[w.fatigue_level || ''] || 'info'} />
                  </div>
                  <div className="grid grid-cols-3 gap-2 text-[11px] mt-2">
                    <div className="bg-slate-800/40 rounded p-2 text-center">
                      <div className="text-slate-500">Jam Kerja</div>
                      <div className={`font-bold ${hoursWorked !== null && hoursWorked > 12 ? 'text-red-400' : 'text-white'}`}>{hoursWorked === null ? '-' : `${hoursWorked}h`}</div>
                    </div>
                    <div className="bg-slate-800/40 rounded p-2 text-center">
                      <div className="text-slate-500">Jam Istirahat</div>
                      <div className={`font-bold ${hoursRest !== null && hoursRest < 6 ? 'text-red-400' : 'text-white'}`}>{hoursRest === null ? '-' : `${hoursRest}h`}</div>
                    </div>
                    <div className="bg-slate-800/40 rounded p-2 text-center">
                      <div className="text-slate-500">Check Terakhir</div>
                      <div className="text-white font-bold">{w.last_check || '-'}</div>
                    </div>
                  </div>
                  {w.fatigue_level === 'HIGH' && (
                    <div className="mt-2 p-2 bg-red-500/10 border border-red-500/20 rounded-lg text-[11px] text-red-400">
                      ⚠️ <strong>REST REQUIRED</strong> — Operator melebihi batas jam kerja. Harus istirahat minimal 8 jam.
                    </div>
                  )}
                </GlassCard>
              );
            })}
          </div>
        )}
      </div>
    </div>
  );
}
