// BlockManagement.tsx — Estate Block Management (Blok Kebun)
import { useState, useEffect, useCallback } from 'react';
import { rpc, isRpcError } from '@/lib/supabase-browser';
import { GlassCard, Badge, LoadingSpinner, EmptyState } from '@/lib/design-system';

interface BlockRow {
  id?: string | number;
  name?: string;
  area?: number | string;
  area_ha?: number | string;
  terrain?: string;
  division?: string;
  status?: string;
}

export default function BlockManagement() {
  const [loading, setLoading] = useState(true);
  const [blocks, setBlocks] = useState<BlockRow[]>([]);
  const [error, setError] = useState<string | null>(null);

  const loadData = useCallback(async () => {
    setLoading(true);
    setError(null);
    try {
      const r = await rpc<{ ok?: boolean; data?: BlockRow[]; msg?: string }>('get_estate_blocks');
      if (isRpcError(r) || !r?.ok) {
        setBlocks([]);
        setError((isRpcError(r) ? r.msg : r?.msg) || 'Gagal memuat data blok.');
      } else {
        setBlocks(Array.isArray(r.data) ? r.data : []);
      }
    } catch (e) {
      setBlocks([]);
      setError(e instanceof Error ? e.message : 'Gagal memuat data blok.');
    }
    setLoading(false);
  }, []);

  useEffect(() => { loadData(); }, [loadData]);

  if (loading) return <div className="min-h-screen bg-gradient-to-b from-slate-900 via-slate-800 to-slate-900 flex items-center justify-center"><LoadingSpinner text="Memuat data blok..." /></div>;

  const totalAreaValues = blocks
    .map(b => Number(b.area ?? b.area_ha))
    .filter(v => Number.isFinite(v));
  const totalArea = totalAreaValues.length > 0
    ? totalAreaValues.reduce((s, v) => s + v, 0)
    : null;
  const activeBlocks = blocks.filter(b => b.status === 'ACTIVE').length;
  const statusColor: Record<string, 'success' | 'info' | 'warning'> = { ACTIVE: 'success', YOUNG: 'info', REPLANTING: 'warning' };

  return (
    <div className="min-h-screen bg-gradient-to-b from-slate-900 via-slate-800 to-slate-900 pb-24">
      <div className="max-w-7xl mx-auto px-4 py-4">
        <h1 className="text-xl font-bold text-white mb-1">🗺️ Blok Kebun</h1>
        <p className="text-xs text-slate-400 mb-4">Manajemen blok perkebunan sawit</p>

        {error && (
          <GlassCard className="p-3 mb-4 border border-red-500/30">
            <p className="text-xs text-red-300 mb-2">{error}</p>
            <button onClick={loadData} className="px-3 py-1.5 rounded-lg text-xs font-semibold bg-red-500/20 text-red-300 hover:bg-red-500/30">
              Muat ulang
            </button>
          </GlassCard>
        )}

        <div className="grid grid-cols-3 gap-2 mb-4">
          <GlassCard className="text-center p-3"><div className="text-xl font-bold text-white">{totalArea === null ? '-' : totalArea.toLocaleString('id-ID')}</div><div className="text-[11px] text-slate-400">Total Ha</div></GlassCard>
          <GlassCard className="text-center p-3"><div className="text-xl font-bold text-green-400">{blocks.length}</div><div className="text-[11px] text-slate-400">Jumlah Blok</div></GlassCard>
          <GlassCard className="text-center p-3"><div className="text-xl font-bold text-amber-400">{activeBlocks}</div><div className="text-[11px] text-slate-400">Active Blok</div></GlassCard>
        </div>

        {blocks.length === 0 ? (
          <EmptyState
            icon="🗺️"
            title={error ? 'Data blok tidak dapat dimuat' : 'Belum ada data blok'}
            subtitle={error ? 'Coba muat ulang setelah koneksi stabil.' : 'Blok kebun akan muncul setelah data terdaftar.'}
          />
        ) : (
          <div className="space-y-2">
            {blocks.map((b, i) => (
              <GlassCard key={b.id ?? i} className="p-3">
                <div className="flex items-center justify-between mb-2">
                  <div>
                    <span className="text-sm font-bold text-white">{b.id ?? '-'}</span>
                    <span className="text-[11px] text-slate-500 ml-2">{b.name || '-'}</span>
                  </div>
                  <Badge status={b.status || '-'} type={b.status ? statusColor[b.status] || 'info' : 'info'} />
                </div>
                <div className="grid grid-cols-4 gap-1 text-[11px]">
                  <div className="bg-slate-800/40 rounded p-1.5 text-center"><div className="text-slate-500">Luas</div><div className="text-white font-bold">{b.area ?? b.area_ha ?? '-'} ha</div></div>
                  <div className="bg-slate-800/40 rounded p-1.5 text-center"><div className="text-slate-500">Terrain</div><div className="text-white font-bold">{b.terrain || '-'}</div></div>
                  <div className="bg-slate-800/40 rounded p-1.5 text-center"><div className="text-slate-500">Divisi</div><div className="text-white font-bold">{b.division || '-'}</div></div>
                  <div className="bg-slate-800/40 rounded p-1.5 text-center"><div className="text-slate-500">Status</div><div className="text-emerald-400 font-bold">{b.status || '-'}</div></div>
                </div>
                <div className="flex justify-between text-[11px] text-slate-500 mt-2">
                  <span>Terrain: {b.terrain || '-'}</span>
                  <span>ID: {b.id ?? '-'}</span>
                </div>
              </GlassCard>
            ))}
          </div>
        )}
      </div>
    </div>
  );
}
