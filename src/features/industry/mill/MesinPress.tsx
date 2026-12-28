import { useState, useEffect, useCallback } from 'react';
import { supabase } from '@/lib/supabase-browser';
import { GlassCard, MetricCard, LoadingSpinner, EmptyState } from '@/lib/design-system';

const STATUS_COLORS: Record<string, string> = {
  RUNNING: 'bg-green-500/20 text-green-400 border-green-500/30',
  STANDBY: 'bg-yellow-500/20 text-yellow-400 border-yellow-500/30',
  MAINTENANCE: 'bg-orange-500/20 text-orange-400 border-orange-500/30',
  OFFLINE: 'bg-slate-500/20 text-slate-400 border-slate-500/30',
};

interface PressRow {
  id?: string | number;
  press_code?: string;
  press_name?: string;
  status?: string;
  rpm?: number | string | null;
  torque_nm?: number | string | null;
  temperature_c?: number | string | null;
  vibration_mm_s?: number | string | null;
  oil_quality?: string | null;
  capacity_tph?: number | string | null;
  next_maintenance?: string | null;
}

function toNumber(v: unknown): number | null {
  if (v === null || v === undefined || v === '') return null;
  const n = Number(v);
  return Number.isFinite(n) ? n : null;
}

function fmtValue(v: unknown): string {
  if (v === null || v === undefined || v === '') return '-';
  return String(v);
}

export default function MesinPress() {
  const [presses, setPresses] = useState<PressRow[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  const loadData = useCallback(async () => {
    setLoading(true);
    setError(null);
    try {
      const { data, error: rpcError } = await supabase.rpc('get_press_status', { p_site_code: null });
      if (rpcError) {
        setPresses([]);
        setError(rpcError.message || 'Gagal memuat data mesin press.');
      } else if (!data?.ok) {
        setPresses([]);
        setError(data?.msg || 'Gagal memuat data mesin press.');
      } else {
        setPresses(Array.isArray(data.data) ? data.data : []);
      }
    } catch (e) {
      setPresses([]);
      setError(e instanceof Error ? e.message : 'Gagal memuat data mesin press.');
    }
    setLoading(false);
  }, []);

  useEffect(() => { loadData(); }, [loadData]);

  if (loading) return <LoadingSpinner text="Memuat data mesin press..." />;

  const running = presses.filter(p => p.status === 'RUNNING');
  const rpmValues = running.map(p => toNumber(p.rpm)).filter((v): v is number => v !== null);
  const avgRpm = rpmValues.length > 0 ? Math.round(rpmValues.reduce((s, v) => s + v, 0) / rpmValues.length) : null;
  const vibrationValues = running.map(p => toNumber(p.vibration_mm_s)).filter((v): v is number => v !== null);
  const avgVibration = vibrationValues.length > 0
    ? (vibrationValues.reduce((s, v) => s + v, 0) / vibrationValues.length).toFixed(1)
    : null;
  const capacityValues = running.map(p => toNumber(p.capacity_tph)).filter((v): v is number => v !== null);
  const totalCapacity = capacityValues.length > 0 ? capacityValues.reduce((s, v) => s + v, 0) : null;

  return (
    <div className="max-w-7xl mx-auto px-4 py-6 pb-28">
      <h1 className="text-2xl font-bold text-white mb-2">⚙️ Mesin Press</h1>
      <p className="text-slate-400 text-sm mb-6">Monitor screw press CPO — Pabrik PKS</p>

      {error && (
        <GlassCard className="p-3 mb-4 border border-red-500/30">
          <p className="text-xs text-red-300 mb-2">{error}</p>
          <button onClick={loadData} className="px-3 py-1.5 rounded-lg text-xs font-semibold bg-red-500/20 text-red-300 hover:bg-red-500/30">
            Muat ulang
          </button>
        </GlassCard>
      )}

      <div className="grid grid-cols-2 md:grid-cols-4 gap-3 mb-6">
        <MetricCard icon="⚙️" value={running.length} label="Press Running" trend={`dari ${presses.length}`} color="green" />
        <MetricCard icon="🔄" value={avgRpm === null ? '-' : avgRpm} label="Avg RPM" trend="Target: 28" color="blue" />
        <MetricCard icon="📊" value={totalCapacity === null ? '-' : totalCapacity.toFixed(1)} label="Total Output" trend="ton/jam" color="teal" />
        <MetricCard
          icon="⚠️"
          value={avgVibration === null ? '-' : avgVibration}
          label="Avg Vibration"
          trend="mm/s (warn: >3)"
          color={avgVibration === null ? 'slate' : Number(avgVibration) > 3 ? 'red' : 'green'}
        />
      </div>

      {presses.length === 0 ? (
        <EmptyState
          icon="⚙️"
          title={error ? 'Data mesin press tidak dapat dimuat' : 'Belum ada data mesin press'}
          subtitle={error ? 'Coba muat ulang setelah koneksi stabil.' : 'Unit press akan muncul setelah data terdaftar.'}
        />
      ) : (
        <div className="space-y-4">
          {presses.map((p, i) => {
            const vibration = toNumber(p.vibration_mm_s);
            const oilQuality = p.oil_quality || null;
            return (
              <GlassCard key={p.id ?? i} title={`${p.press_code || '-'} — ${p.press_name || '-'}`} icon="⚙️" accent={p.status === 'RUNNING' ? 'green' : 'slate'}>
                <div className="grid grid-cols-2 md:grid-cols-4 gap-4">
                  <div>
                    <p className="text-[11px] text-slate-500 uppercase">Status</p>
                    <span className={`inline-block px-2 py-0.5 rounded-full text-xs font-bold border ${STATUS_COLORS[p.status || ''] || 'bg-slate-500/20 text-slate-400 border-slate-500/30'}`}>{p.status || '-'}</span>
                  </div>
                  <div>
                    <p className="text-[11px] text-slate-500 uppercase">RPM</p>
                    <p className="text-lg font-bold text-white">{fmtValue(p.rpm)}</p>
                  </div>
                  <div>
                    <p className="text-[11px] text-slate-500 uppercase">Torque</p>
                    <p className="text-lg font-bold text-white">{fmtValue(p.torque_nm)} Nm</p>
                  </div>
                  <div>
                    <p className="text-[11px] text-slate-500 uppercase">Suhu</p>
                    <p className="text-lg font-bold text-white">{fmtValue(p.temperature_c)}°C</p>
                  </div>
                  <div>
                    <p className="text-[11px] text-slate-500 uppercase">Vibrasi</p>
                    <p className={`text-lg font-bold ${vibration === null ? 'text-slate-400' : vibration > 3 ? 'text-red-400' : 'text-green-400'}`}>
                      {vibration === null ? '-' : `${vibration} mm/s`}
                    </p>
                  </div>
                  <div>
                    <p className="text-[11px] text-slate-500 uppercase">Oil Quality</p>
                    <p className={`text-sm font-bold ${oilQuality === null ? 'text-slate-400' : oilQuality === 'GOOD' ? 'text-green-400' : 'text-orange-400'}`}>{oilQuality || '-'}</p>
                  </div>
                  <div>
                    <p className="text-[11px] text-slate-500 uppercase">Kapasitas</p>
                    <p className="text-sm text-white">{fmtValue(p.capacity_tph)} ton/jam</p>
                  </div>
                  <div>
                    <p className="text-[11px] text-slate-500 uppercase">Maintenance</p>
                    <p className="text-xs text-slate-300">Next: {p.next_maintenance || '-'}</p>
                  </div>
                </div>
              </GlassCard>
            );
          })}
        </div>
      )}
    </div>
  );
}
