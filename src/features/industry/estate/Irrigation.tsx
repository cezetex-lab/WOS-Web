// Irrigation.tsx — Estate Irrigation System Monitoring
import { useState, useEffect, useCallback } from 'react';
import { rpc, isRpcError } from '@/lib/supabase-browser';
import { GlassCard, Badge, LoadingSpinner, EmptyState } from '@/lib/design-system';

interface IrrigationRow {
  id?: string | number | null;
  date?: string | null;
  block_name?: string | null;
  water_level?: number | string | null;
  ph_level?: number | string | null;
  status?: string | null;
  operator_nama?: string | null;
}

function toNumber(v: unknown): number | null {
  if (v === null || v === undefined || v === '') return null;
  const n = Number(v);
  return Number.isFinite(n) ? n : null;
}

export default function Irrigation() {
  const [loading, setLoading] = useState(true);
  const [zones, setZones] = useState<IrrigationRow[]>([]);
  const [error, setError] = useState<string | null>(null);

  const loadData = useCallback(async () => {
    setLoading(true);
    setError(null);
    try {
      const r = await rpc<{ ok?: boolean; data?: IrrigationRow[]; msg?: string }>('get_irrigation_status', { p_bu_id: null });
      if (isRpcError(r) || !r?.ok) {
        setZones([]);
        setError((isRpcError(r) ? r.msg : r?.msg) || 'Gagal memuat data irigasi.');
      } else {
        setZones(Array.isArray(r.data) ? r.data : []);
      }
    } catch (e) {
      setZones([]);
      setError(e instanceof Error ? e.message : 'Gagal memuat data irigasi.');
    }
    setLoading(false);
  }, []);

  useEffect(() => { loadData(); }, [loadData]);

  if (loading) return <div className="min-h-screen bg-gradient-to-b from-slate-900 via-slate-800 to-slate-900 flex items-center justify-center"><LoadingSpinner text="Memuat data irigrasi..." /></div>;

  const activeZones = zones.filter(z => z.status === 'ACTIVE').length;
  const levels = zones.map(z => toNumber(z.water_level)).filter((v): v is number => v !== null);
  const avgWater = levels.length > 0 ? levels.reduce((s, v) => s + v, 0) / levels.length : null;

  return (
    <div className="min-h-screen bg-gradient-to-b from-slate-900 via-slate-800 to-slate-900 pb-24">
      <div className="max-w-7xl mx-auto px-4 py-4">
        <h1 className="text-xl font-bold text-white mb-1">💧 Irigasi</h1>
        <p className="text-xs text-slate-400 mb-4">Monitoring sistem pengairan kebun</p>

        {error && (
          <GlassCard className="p-3 mb-4 border border-red-500/30">
            <p className="text-xs text-red-300 mb-2">{error}</p>
            <button onClick={loadData} className="px-3 py-1.5 rounded-lg text-xs font-semibold bg-red-500/20 text-red-300 hover:bg-red-500/30">
              Muat ulang
            </button>
          </GlassCard>
        )}

        {(!error || zones.length > 0) && (
          <div className="grid grid-cols-3 gap-2 mb-4">
            <GlassCard className="text-center p-3"><div className="text-xl font-bold text-blue-400">{activeZones}</div><div className="text-[11px] text-slate-400">Active Zones</div></GlassCard>
            <GlassCard className="text-center p-3"><div className="text-xl font-bold text-emerald-400">{avgWater === null ? '-' : avgWater.toFixed(1)}</div><div className="text-[11px] text-slate-400">Avg Water Level</div></GlassCard>
            <GlassCard className="text-center p-3"><div className="text-xl font-bold text-amber-400">{zones.length}</div><div className="text-[11px] text-slate-400">Total Data</div></GlassCard>
          </div>
        )}

        {zones.length === 0 ? (
          <EmptyState
            icon="💧"
            title={error ? 'Data irigasi tidak dapat dimuat' : 'Belum ada data irigasi'}
            subtitle={error ? 'Coba muat ulang setelah koneksi stabil.' : 'Data pengairan akan muncul setelah dicatat.'}
          />
        ) : (
          <div className="space-y-2">
            {zones.map((z, i) => (
              <GlassCard key={i} className="p-3">
                <div className="flex items-center justify-between mb-2">
                  <span className="text-sm font-bold text-white">{z.block_name || '-'}</span>
                  <Badge status={z.status || '-'} type={z.status === 'ACTIVE' ? 'success' : z.status === 'MAINTENANCE' ? 'warning' : 'info'} />
                </div>
                <div className="grid grid-cols-3 gap-1 text-[11px]">
                  <div className="bg-slate-800/40 rounded p-1.5 text-center"><div className="text-slate-500">Water Level</div><div className="text-blue-400 font-bold">{z.water_level ?? '-'}</div></div>
                  <div className="bg-slate-800/40 rounded p-1.5 text-center"><div className="text-slate-500">pH</div><div className="text-white font-bold">{z.ph_level ?? '-'}</div></div>
                  <div className="bg-slate-800/40 rounded p-1.5 text-center"><div className="text-slate-500">Tanggal</div><div className="text-white font-bold">{z.date || '-'}</div></div>
                </div>
                <div className="flex justify-between text-[11px] text-slate-500 mt-2">
                  <span>👤 {z.operator_nama || '-'}</span>
                  <span>ID: {z.id ?? '-'}</span>
                </div>
              </GlassCard>
            ))}
          </div>
        )}
      </div>
    </div>
  );
}
