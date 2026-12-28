import { useState, useEffect, useCallback } from 'react';
import { supabase } from '@/lib/supabase-browser';
import { GlassCard, MetricCard, LoadingSpinner, EmptyState } from '@/lib/design-system';

const STATUS_COLORS: Record<string, string> = {
  RUNNING: 'bg-green-500/20 text-green-400 border-green-500/30',
  STANDBY: 'bg-yellow-500/20 text-yellow-400 border-yellow-500/30',
  MAINTENANCE: 'bg-orange-500/20 text-orange-400 border-orange-500/30',
  OFFLINE: 'bg-slate-500/20 text-slate-400 border-slate-500/30',
};

interface BoilerRow {
  id?: string | number;
  boiler_code?: string;
  boiler_name?: string;
  status?: string;
  temperature_c?: number | string | null;
  pressure_bar?: number | string | null;
  steam_flow_kg_hr?: number | string | null;
  efficiency_pct?: number | string | null;
  fuel_type?: string | null;
  fuel_consumption_kg_hr?: number | string | null;
  next_maintenance?: string | null;
}

function toNumber(v: unknown): number | null {
  if (v === null || v === undefined || v === '') return null;
  const n = Number(v);
  return Number.isFinite(n) ? n : null;
}

function fmtNumber(v: unknown): string {
  const n = toNumber(v);
  return n === null ? '-' : n.toLocaleString('id-ID');
}

function fmtUnit(v: unknown, unit: string): string {
  const s = fmtNumber(v);
  return s === '-' ? '-' : `${s} ${unit}`;
}

export default function BoilerMonitor() {
  const [boilers, setBoilers] = useState<BoilerRow[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  const loadData = useCallback(async () => {
    setLoading(true);
    setError(null);
    try {
      const { data, error: rpcError } = await supabase.rpc('get_boiler_status', { p_site_code: null });
      if (rpcError) {
        setBoilers([]);
        setError(rpcError.message || 'Gagal memuat data boiler.');
      } else if (!data?.ok) {
        setBoilers([]);
        setError(data?.msg || 'Gagal memuat data boiler.');
      } else {
        setBoilers(Array.isArray(data.data) ? data.data : []);
      }
    } catch (e) {
      setBoilers([]);
      setError(e instanceof Error ? e.message : 'Gagal memuat data boiler.');
    }
    setLoading(false);
  }, []);

  useEffect(() => { loadData(); }, [loadData]);

  if (loading) return <LoadingSpinner text="Memuat data boiler..." />;

  const running = boilers.filter(b => b.status === 'RUNNING');
  const steamValues = running.map(b => toNumber(b.steam_flow_kg_hr)).filter((v): v is number => v !== null);
  const totalSteam = steamValues.length > 0 ? steamValues.reduce((s, v) => s + v, 0) : null;
  const efficiencyValues = running.map(b => toNumber(b.efficiency_pct)).filter((v): v is number => v !== null);
  const avgEfficiency = efficiencyValues.length > 0
    ? (efficiencyValues.reduce((s, v) => s + v, 0) / efficiencyValues.length).toFixed(1)
    : null;
  const mainTemp = toNumber(running[0]?.temperature_c);

  return (
    <div className="max-w-7xl mx-auto px-4 py-6 pb-28">
      <h1 className="text-2xl font-bold text-white mb-2">🔥 Boiler Monitor</h1>
      <p className="text-slate-400 text-sm mb-6">Real-time status ketel uap — Pabrik PKS</p>

      {error && (
        <GlassCard className="p-3 mb-4 border border-red-500/30">
          <p className="text-xs text-red-300 mb-2">{error}</p>
          <button onClick={loadData} className="px-3 py-1.5 rounded-lg text-xs font-semibold bg-red-500/20 text-red-300 hover:bg-red-500/30">
            Muat ulang
          </button>
        </GlassCard>
      )}

      <div className="grid grid-cols-2 md:grid-cols-4 gap-3 mb-6">
        <MetricCard icon="🔥" value={running.length} label="Boiler Running" trend={`dari ${boilers.length} unit`} color="green" />
        <MetricCard icon="💨" value={totalSteam === null ? '-' : `${(totalSteam / 1000).toFixed(1)}K`} label="Steam Flow" trend="kg/jam" color="blue" />
        <MetricCard icon="⚡" value={avgEfficiency === null ? '-' : `${avgEfficiency}%`} label="Avg Efficiency" trend="Target: 80%" color="teal" />
        <MetricCard icon="🌡️" value={mainTemp === null ? '-' : mainTemp} label="Suhu Utama" trend="°C" color="orange" />
      </div>

      {boilers.length === 0 ? (
        <EmptyState
          icon="🔥"
          title={error ? 'Data boiler tidak dapat dimuat' : 'Belum ada data boiler'}
          subtitle={error ? 'Coba muat ulang setelah koneksi stabil.' : 'Unit boiler akan muncul setelah data terdaftar.'}
        />
      ) : (
        <div className="space-y-4">
          {boilers.map((b, i) => (
            <GlassCard key={b.id ?? i} title={`${b.boiler_code || '-'} — ${b.boiler_name || '-'}`} icon="🔥" accent={b.status === 'RUNNING' ? 'green' : 'slate'}>
              <div className="grid grid-cols-2 md:grid-cols-4 gap-4">
                <div>
                  <p className="text-[11px] text-slate-500 uppercase">Status</p>
                  <span className={`inline-block px-2 py-0.5 rounded-full text-xs font-bold border ${STATUS_COLORS[b.status || ''] || 'bg-slate-500/20 text-slate-400 border-slate-500/30'}`}>{b.status || '-'}</span>
                </div>
                <div>
                  <p className="text-[11px] text-slate-500 uppercase">Suhu</p>
                  <p className="text-lg font-bold text-white">{fmtUnit(b.temperature_c, '°C')}</p>
                </div>
                <div>
                  <p className="text-[11px] text-slate-500 uppercase">Tekanan</p>
                  <p className="text-lg font-bold text-white">{fmtUnit(b.pressure_bar, 'bar')}</p>
                </div>
                <div>
                  <p className="text-[11px] text-slate-500 uppercase">Steam Flow</p>
                  <p className="text-lg font-bold text-white">{fmtUnit(b.steam_flow_kg_hr, 'kg/jam')}</p>
                </div>
                <div>
                  <p className="text-[11px] text-slate-500 uppercase">Efisiensi</p>
                  <p className="text-lg font-bold text-teal-400">{fmtUnit(b.efficiency_pct, '%')}</p>
                </div>
                <div>
                  <p className="text-[11px] text-slate-500 uppercase">Bahan Bakar</p>
                  <p className="text-sm text-white">{b.fuel_type || '-'}</p>
                </div>
                <div>
                  <p className="text-[11px] text-slate-500 uppercase">Konsumsi BB</p>
                  <p className="text-sm text-white">{fmtUnit(b.fuel_consumption_kg_hr, 'kg/jam')}</p>
                </div>
                <div>
                  <p className="text-[11px] text-slate-500 uppercase">Maintenance</p>
                  <p className="text-xs text-slate-300">Next: {b.next_maintenance || '-'}</p>
                </div>
              </div>
            </GlassCard>
          ))}
        </div>
      )}
    </div>
  );
}
