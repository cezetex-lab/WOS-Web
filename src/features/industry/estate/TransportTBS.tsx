// TransportTBS.tsx — Estate Transport TBS (Truck Dispatch)
import { useState, useEffect, useCallback } from 'react';
import { rpc, isRpcError } from '@/lib/supabase-browser';
import { GlassCard, Badge, LoadingSpinner, EmptyState } from '@/lib/design-system';

interface DispatchRow {
  id?: string | number | null;
  truck?: string | null;
  driver?: string | null;
  from?: string | null;
  weight_ton?: number | string | null;
  status?: string | null;
  depart?: string | null;
  arrive?: string | null;
  destination?: string | null;
}

function toNumber(v: unknown): number | null {
  if (v === null || v === undefined || v === '') return null;
  const n = Number(v);
  return Number.isFinite(n) ? n : null;
}

export default function TransportTBS() {
  const [loading, setLoading] = useState(true);
  const [dispatches, setDispatches] = useState<DispatchRow[]>([]);
  const [error, setError] = useState<string | null>(null);

  const loadData = useCallback(async () => {
    setLoading(true);
    setError(null);
    try {
      const r = await rpc<{ ok?: boolean; data?: DispatchRow[]; msg?: string }>('get_transport_dispatch');
      if (isRpcError(r) || !r?.ok) {
        setDispatches([]);
        setError((isRpcError(r) ? r.msg : r?.msg) || 'Gagal memuat data transport.');
      } else {
        setDispatches(Array.isArray(r.data) ? r.data : []);
      }
    } catch (e) {
      setDispatches([]);
      setError(e instanceof Error ? e.message : 'Gagal memuat data transport.');
    }
    setLoading(false);
  }, []);

  useEffect(() => { loadData(); }, [loadData]);

  if (loading) return <div className="min-h-screen bg-gradient-to-b from-slate-900 via-slate-800 to-slate-900 flex items-center justify-center"><LoadingSpinner text="Memuat transport..." /></div>;

  const statusColor: Record<string, string> = { DELIVERED: 'success', IN_TRANSIT: 'info', LOADING: 'warning', SCHEDULED: 'default' };
  const total = dispatches.length > 0 && dispatches.every(d => toNumber(d.weight_ton) !== null)
    ? dispatches.reduce((s, d) => s + (toNumber(d.weight_ton) as number), 0)
    : null;
  const deliveredRows = dispatches.filter(d => d.status === 'DELIVERED');
  const delivered = dispatches.length === 0 || deliveredRows.some(d => toNumber(d.weight_ton) === null)
    ? null
    : deliveredRows.reduce((s, d) => s + (toNumber(d.weight_ton) as number), 0);

  return (
    <div className="min-h-screen bg-gradient-to-b from-slate-900 via-slate-800 to-slate-900 pb-24">
      <div className="max-w-7xl mx-auto px-4 py-4">
        <h1 className="text-xl font-bold text-white mb-1">🚛 Transport TBS</h1>
        <p className="text-xs text-slate-400 mb-4">Jadwal & tracking pengiriman TBS ke pabrik</p>

        {error && (
          <GlassCard className="p-3 mb-4 border border-red-500/30">
            <p className="text-xs text-red-300 mb-2">{error}</p>
            <button onClick={loadData} className="px-3 py-1.5 rounded-lg text-xs font-semibold bg-red-500/20 text-red-300 hover:bg-red-500/30">
              Muat ulang
            </button>
          </GlassCard>
        )}

        {(!error || dispatches.length > 0) && (
          <div className="grid grid-cols-2 gap-2 mb-4">
            <GlassCard className="p-3"><div className="text-lg font-bold text-emerald-400">{delivered === null ? '-' : `${delivered.toLocaleString('id-ID')} ton`}</div><div className="text-[11px] text-slate-400">Terkirim Hari Ini</div></GlassCard>
            <GlassCard className="p-3"><div className="text-lg font-bold text-white">{total === null ? '-' : `${total.toLocaleString('id-ID')} ton`}</div><div className="text-[11px] text-slate-400">Total Dispatch</div></GlassCard>
          </div>
        )}

        {dispatches.length === 0 ? (
          <EmptyState
            icon="🚛"
            title={error ? 'Data transport tidak dapat dimuat' : 'Belum ada dispatch hari ini'}
            subtitle={error ? 'Coba muat ulang setelah koneksi stabil.' : 'Data dispatch akan muncul setelah dijadwalkan.'}
          />
        ) : (
          <div className="space-y-2">
            {dispatches.map((d, i) => (
              <GlassCard key={i} className="p-3">
                <div className="flex items-center justify-between mb-1">
                  <div className="flex items-center gap-2">
                    <span className="text-xl">🚛</span>
                    <div>
                      <span className="text-sm font-bold text-white">{d.id ?? '-'}</span>
                      <span className="text-[11px] text-slate-500 ml-2">{d.truck || '-'} • {d.driver || '-'}</span>
                    </div>
                  </div>
                  <Badge status={d.status || '-'} type={statusColor[d.status || ''] || 'default'} />
                </div>
                <div className="grid grid-cols-3 gap-1 text-[11px] mt-2">
                  <div className="bg-slate-800/40 rounded p-1.5 text-center"><div className="text-slate-500">Dari</div><div className="text-white font-bold">{d.from || '-'}</div></div>
                  <div className="bg-slate-800/40 rounded p-1.5 text-center"><div className="text-slate-500">Tonase</div><div className="text-emerald-400 font-bold">{toNumber(d.weight_ton) === null ? '-' : `${d.weight_ton} ton`}</div></div>
                  <div className="bg-slate-800/40 rounded p-1.5 text-center"><div className="text-slate-500">ETA</div><div className="text-white font-bold">{d.arrive || d.depart || '-'}</div></div>
                </div>
              </GlassCard>
            ))}
          </div>
        )}
      </div>
    </div>
  );
}
