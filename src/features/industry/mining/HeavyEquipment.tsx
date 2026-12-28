// HeavyEquipment.tsx — Mining Heavy Equipment Monitor
import { useState, useEffect, useCallback } from 'react';
import { rpc, isRpcError } from '@/lib/supabase-browser';
import { GlassCard, Badge, LoadingSpinner, EmptyState } from '@/lib/design-system';

const STATUS_COLOR: Record<string, string> = { 'OPERATIONAL': 'success', 'MAINTENANCE': 'warning', 'BREAKDOWN': 'danger', 'IDLE': 'info' };

interface EquipmentRow {
  id?: string | null;
  type?: string | null;
  brand?: string | null;
  status?: string | null;
  operator?: string | null;
  zone?: string | null;
  hours?: number | string | null;
  fuel_level?: number | string | null;
  next_service?: string | null;
}

function toNumber(v: unknown): number | null {
  if (v === null || v === undefined || v === '') return null;
  const n = Number(v);
  return Number.isFinite(n) ? n : null;
}

export default function HeavyEquipment() {
  const [loading, setLoading] = useState(true);
  const [equipment, setEquipment] = useState<EquipmentRow[]>([]);
  const [filter, setFilter] = useState('ALL');
  const [error, setError] = useState<string | null>(null);

  const loadData = useCallback(async () => {
    setLoading(true);
    setError(null);
    try {
      const r = await rpc<{ ok?: boolean; data?: EquipmentRow[]; msg?: string }>('get_heavy_equipment', { p_nrp: null });
      if (isRpcError(r) || !r?.ok) {
        setEquipment([]);
        setError((isRpcError(r) ? r.msg : r?.msg) || 'Gagal memuat data alat berat.');
      } else {
        setEquipment(Array.isArray(r.data) ? r.data : []);
      }
    } catch (e) {
      setEquipment([]);
      setError(e instanceof Error ? e.message : 'Gagal memuat data alat berat.');
    }
    setLoading(false);
  }, []);

  useEffect(() => { loadData(); }, [loadData]);

  if (loading) return <div className="min-h-screen bg-gradient-to-b from-slate-900 via-slate-800 to-slate-900 flex items-center justify-center"><LoadingSpinner text="Memuat alat berat..." /></div>;

  const operational = equipment.filter(e => e.status === 'OPERATIONAL').length;
  const maintenance = equipment.filter(e => e.status === 'MAINTENANCE').length;
  const breakdown = equipment.filter(e => e.status === 'BREAKDOWN').length;
  const filtered = filter === 'ALL' ? equipment : equipment.filter(e => e.status === filter);

  return (
    <div className="min-h-screen bg-gradient-to-b from-slate-900 via-slate-800 to-slate-900 pb-24">
      <div className="max-w-7xl mx-auto px-4 py-4">
        <h1 className="text-xl font-bold text-white mb-1">🏗️ Heavy Equipment</h1>
        <p className="text-xs text-slate-400 mb-4">Monitor unit alat berat pertambangan</p>

        {error && (
          <GlassCard className="p-3 mb-4 border border-red-500/30">
            <p className="text-xs text-red-300 mb-2">{error}</p>
            <button onClick={loadData} className="px-3 py-1.5 rounded-lg text-xs font-semibold bg-red-500/20 text-red-300 hover:bg-red-500/30">
              Muat ulang
            </button>
          </GlassCard>
        )}

        {/* Stats */}
        {(!error || equipment.length > 0) && (
          <div className="grid grid-cols-4 gap-2 mb-4">
            <GlassCard className="text-center p-2"><div className="text-xl font-bold text-white">{equipment.length}</div><div className="text-[11px] text-slate-400">Total Unit</div></GlassCard>
            <GlassCard className="text-center p-2"><div className="text-xl font-bold text-emerald-400">{operational}</div><div className="text-[11px] text-slate-400">Operasional</div></GlassCard>
            <GlassCard className="text-center p-2"><div className="text-xl font-bold text-amber-400">{maintenance}</div><div className="text-[11px] text-slate-400">Maintenance</div></GlassCard>
            <GlassCard className="text-center p-2"><div className="text-xl font-bold text-red-400">{breakdown}</div><div className="text-[11px] text-slate-400">Breakdown</div></GlassCard>
          </div>
        )}

        {equipment.length > 0 && (
          <div className="flex gap-2 mb-4 overflow-x-auto pb-2">
            {['ALL', 'OPERATIONAL', 'MAINTENANCE', 'BREAKDOWN', 'IDLE'].map(f => (
              <button key={f} onClick={() => setFilter(f)} className={`px-3 py-1.5 rounded-lg text-xs font-semibold whitespace-nowrap transition-all ${filter === f ? 'bg-teal-500/20 text-teal-400' : 'bg-white/5 text-slate-400 hover:text-white'}`}>
                {f === 'ALL' ? '📋 Semua' : f === 'OPERATIONAL' ? '✅ Operasional' : f === 'MAINTENANCE' ? '🔧 Maintenance' : f === 'BREAKDOWN' ? '❌ Breakdown' : '⏸️ Idle'} ({f === 'ALL' ? equipment.length : equipment.filter(e => e.status === f).length})
              </button>
            ))}
          </div>
        )}

        {/* Equipment Cards */}
        {equipment.length === 0 ? (
          <EmptyState
            icon="🏗️"
            title={error ? 'Data alat berat tidak dapat dimuat' : 'Belum ada unit alat berat'}
            subtitle={error ? 'Coba muat ulang setelah koneksi stabil.' : 'Data unit akan muncul setelah terdaftar.'}
          />
        ) : filtered.length === 0 ? (
          <EmptyState
            icon="🏗️"
            title={`Tidak ada unit berstatus ${filter}`}
            subtitle="Pilih filter lain untuk melihat unit."
          />
        ) : (
          <div className="space-y-2">
            {filtered.map((eq, i) => {
              const hours = toNumber(eq.hours);
              const fuel = toNumber(eq.fuel_level);
              return (
                <GlassCard key={i} className="p-3">
                  <div className="flex items-center justify-between mb-2">
                    <div className="flex items-center gap-2">
                      <span className="text-lg">{eq.type === 'Excavator' ? '🏗️' : eq.type === 'Dump Truck' ? '🚛' : eq.type === 'Bulldozer' ? '🚜' : eq.type === 'Drill Rig' ? '🔩' : '🏗️'}</span>
                      <div>
                        <span className="text-sm font-bold text-white">{eq.id || '-'}</span>
                        <span className="text-[11px] text-slate-500 ml-2">{eq.brand || '-'}</span>
                      </div>
                    </div>
                    <Badge status={eq.status || '-'} type={STATUS_COLOR[eq.status || ''] || 'info'} />
                  </div>
                  <div className="grid grid-cols-2 gap-2 text-[11px]">
                    <div className="bg-slate-800/40 rounded-lg p-2">
                      <div className="text-slate-500">Operator</div>
                      <div className="text-white font-semibold">{eq.operator || '-'}</div>
                    </div>
                    <div className="bg-slate-800/40 rounded-lg p-2">
                      <div className="text-slate-500">Zone</div>
                      <div className="text-white font-semibold">{eq.zone || '-'}</div>
                    </div>
                    <div className="bg-slate-800/40 rounded-lg p-2">
                      <div className="text-slate-500">Engine Hours</div>
                      <div className="text-white font-semibold">{hours === null ? '-' : `${hours.toLocaleString('id-ID')}h`}</div>
                    </div>
                    <div className="bg-slate-800/40 rounded-lg p-2">
                      <div className="text-slate-500">Fuel Level</div>
                      <div className={`font-semibold ${fuel === null ? 'text-slate-400' : fuel < 30 ? 'text-red-400' : fuel < 60 ? 'text-amber-400' : 'text-emerald-400'}`}>{fuel === null ? '-' : `${fuel}%`}</div>
                    </div>
                  </div>
                  <div className="mt-2 text-[11px] text-slate-500">Next service: <span className={eq.next_service === 'OVERDUE' ? 'text-red-400 font-bold' : 'text-slate-400'}>{eq.next_service || '-'}</span></div>
                </GlassCard>
              );
            })}
          </div>
        )}
      </div>
    </div>
  );
}
