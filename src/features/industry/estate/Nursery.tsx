// Nursery.tsx — Estate Nursery (Persemaian Bibit)
import { useState, useEffect, useCallback } from 'react';
import { rpc, isRpcError } from '@/lib/supabase-browser';
import { GlassCard, Badge, LoadingSpinner, EmptyState } from '@/lib/design-system';

interface NurseryRow {
  id?: string | number | null;
  block?: string | null;
  seedling_count?: number | string | null;
  age_months?: number | string | null;
  species?: string | null;
  health?: string | null;
  next_transfer?: string | null;
}

function toNumber(v: unknown): number | null {
  if (v === null || v === undefined || v === '') return null;
  const n = Number(v);
  return Number.isFinite(n) ? n : null;
}

const HEALTH_COLOR: Record<string, string> = { EXCELLENT: 'success', GOOD: 'success', FAIR: 'warning', POOR: 'danger' };

export default function Nursery() {
  const [loading, setLoading] = useState(true);
  const [seedlings, setSeedlings] = useState<NurseryRow[]>([]);
  const [error, setError] = useState<string | null>(null);

  const loadData = useCallback(async () => {
    setLoading(true);
    setError(null);
    try {
      const r = await rpc<{ ok?: boolean; data?: NurseryRow[]; msg?: string }>('get_nursery_data');
      if (isRpcError(r) || !r?.ok) {
        setSeedlings([]);
        setError((isRpcError(r) ? r.msg : r?.msg) || 'Gagal memuat data nursery.');
      } else {
        setSeedlings(Array.isArray(r.data) ? r.data : []);
      }
    } catch (e) {
      setSeedlings([]);
      setError(e instanceof Error ? e.message : 'Gagal memuat data nursery.');
    }
    setLoading(false);
  }, []);

  useEffect(() => { loadData(); }, [loadData]);

  if (loading) return <div className="min-h-screen bg-gradient-to-b from-slate-900 via-slate-800 to-slate-900 flex items-center justify-center"><LoadingSpinner text="Memuat nursery..." /></div>;

  const counts = seedlings.map(s => toNumber(s.seedling_count));
  const totalSeedlings = seedlings.length > 0 && counts.every(v => v !== null)
    ? (counts as number[]).reduce((s, v) => s + v, 0)
    : null;

  return (
    <div className="min-h-screen bg-gradient-to-b from-slate-900 via-slate-800 to-slate-900 pb-24">
      <div className="max-w-7xl mx-auto px-4 py-4">
        <h1 className="text-xl font-bold text-white mb-1">🌱 Nursery</h1>
        <p className="text-xs text-slate-400 mb-4">Persemaian bibit sawit</p>

        {error && (
          <GlassCard className="p-3 mb-4 border border-red-500/30">
            <p className="text-xs text-red-300 mb-2">{error}</p>
            <button onClick={loadData} className="px-3 py-1.5 rounded-lg text-xs font-semibold bg-red-500/20 text-red-300 hover:bg-red-500/30">
              Muat ulang
            </button>
          </GlassCard>
        )}

        {(!error || seedlings.length > 0) && (
          <div className="grid grid-cols-2 gap-2 mb-4">
            <GlassCard className="p-3"><div className="text-lg font-bold text-green-400">{totalSeedlings === null ? '-' : totalSeedlings.toLocaleString('id-ID')}</div><div className="text-[11px] text-slate-400">Total Bibit</div></GlassCard>
            <GlassCard className="p-3"><div className="text-lg font-bold text-blue-400">{seedlings.length}</div><div className="text-[11px] text-slate-400">Jumlah Blok</div></GlassCard>
          </div>
        )}

        {seedlings.length === 0 ? (
          <EmptyState
            icon="🌱"
            title={error ? 'Data nursery tidak dapat dimuat' : 'Belum ada data nursery'}
            subtitle={error ? 'Coba muat ulang setelah koneksi stabil.' : 'Data persemaian akan muncul setelah dicatat.'}
          />
        ) : (
          <div className="space-y-2">
            {seedlings.map((n, i) => (
              <GlassCard key={i} className="p-3">
                <div className="flex items-center justify-between mb-2">
                  <div className="flex items-center gap-2">
                    <span className="text-lg">🌱</span>
                    <div>
                      <span className="text-sm font-bold text-white">{n.block || '-'}</span>
                      <span className="text-[11px] text-slate-500 ml-2">{n.species || '-'}</span>
                    </div>
                  </div>
                  <Badge status={n.health || '-'} type={HEALTH_COLOR[n.health || ''] || 'info'} />
                </div>
                <div className="grid grid-cols-3 gap-1 text-[11px]">
                  <div className="bg-slate-800/40 rounded p-1.5 text-center"><div className="text-slate-500">Jumlah</div><div className="text-white font-bold">{toNumber(n.seedling_count) === null ? '-' : Number(n.seedling_count).toLocaleString('id-ID')}</div></div>
                  <div className="bg-slate-800/40 rounded p-1.5 text-center"><div className="text-slate-400">Umur</div><div className="text-white font-bold">{toNumber(n.age_months) === null ? '-' : `${n.age_months} bln`}</div></div>
                  <div className="bg-slate-800/40 rounded p-1.5 text-center"><div className="text-slate-500">Transfer</div><div className="text-white font-bold">{n.next_transfer || '-'}</div></div>
                </div>
                <div className="text-[11px] text-slate-500 mt-2">ID: {n.id ?? '-'}</div>
              </GlassCard>
            ))}
          </div>
        )}
      </div>
    </div>
  );
}
