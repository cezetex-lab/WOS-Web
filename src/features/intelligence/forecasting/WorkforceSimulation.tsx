// ============================================================
// WorkforceSimulation.tsx — #90 Workforce Simulation
// RPC: run_simulation, get_simulations
// ============================================================

import React, { useState, useEffect, useCallback } from 'react';
import { supabase, getSession } from '@/lib/supabase-browser';
import useAdminAuth from '@/hooks/useAdminAuth';
import {
  PageLayout, GlassCard, Button, LoadingSpinner,
  EmptyState, StatItem
} from '@/lib/design-system';

interface ModalProps { onClose: () => void; title: string; children: React.ReactNode; }
function Modal({ onClose, title, children }: ModalProps) {
  useAdminAuth(["admin_pusat"]);
  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/60 p-4" onClick={onClose}>
      <div className="bg-slate-900 border border-slate-700 rounded-2xl w-full max-w-md max-h-[80vh] overflow-y-auto p-4" onClick={e => e.stopPropagation()}>
        <div className="flex items-center justify-between mb-3">
          <h3 className="text-white font-semibold text-sm">{title}</h3>
          <button onClick={onClose} className="text-slate-400 hover:text-white text-lg">✕</button>
        </div>
        {children}
      </div>
    </div>
  );
}

const PRESET_SCENARIOS = [
  { name: 'Best Case', turnover: -5, hiring: 10, budget: 5, kpi: 15 },
  { name: 'Worst Case', turnover: 20, hiring: -5, budget: -15, kpi: -10 },
  { name: 'Status Quo', turnover: 0, hiring: 0, budget: 0, kpi: 0 },
  { name: 'Growth Mode', turnover: -3, hiring: 20, budget: 10, kpi: 10 },
];

function toNumber(v: unknown): number | null {
  if (v === null || v === undefined || v === '') return null;
  const n = Number(v);
  return Number.isFinite(n) ? n : null;
}

export default function WorkforceSimulation() {
  const nrp = getSession()?.nrp;
  const [loading, setLoading] = useState(true);
  const [simulating, setSimulating] = useState(false);
  const [simulations, setSimulations] = useState<any[]>([]);
  const [selectedScenario, setSelectedScenario] = useState<string | null>(null);
  const [params, setParams] = useState<Record<string, number>>({ turnover: 0, hiring: 0, budget: 0, kpi: 0 });
  const [result, setResult] = useState<any>(null);

  const fetchSimulations = useCallback(async () => {
    setLoading(true);
    try {
      const { data, error } = await supabase.rpc('get_simulations');
      if (error) {
        setSimulations([]);
      } else if (Array.isArray(data)) {
        setSimulations(data);
      } else if (Array.isArray(data?.data)) {
        setSimulations(data.data);
      } else {
        setSimulations([]);
      }
    } catch (e) {
      setSimulations([]);
    }
    setLoading(false);
  }, []);

  useEffect(() => { fetchSimulations(); }, [fetchSimulations]);

  const runSimulation = async () => {
    setSimulating(true);
    setResult(null);
    try {
      // RPC run_simulation(p_turnover_change) mengembalikan current_hc/projected_hc/current_profit/projected_profit.
      const { data, error } = await supabase.rpc('run_simulation', { p_turnover_change: params.turnover ?? 0 });
      if (error) {
        setResult({ error: error.message || 'Gagal menjalankan simulasi' });
        return;
      }
      if (!data?.ok) {
        setResult({ error: data?.msg || 'Simulasi ditolak server.' });
        return;
      }
      const raw: Record<string, unknown> = (data.result && typeof data.result === 'object')
        ? (data.result as Record<string, unknown>)
        : (data as Record<string, unknown>);
      const currentHc = toNumber(raw.current_hc);
      const projectedHc = toNumber(raw.projected_hc) ?? toNumber(raw.new_hc);
      const currentProfit = toNumber(raw.current_profit);
      const projectedProfit = toNumber(raw.projected_profit);
      const profitImpact = toNumber(raw.profit_impact) ??
        (currentProfit !== null && projectedProfit !== null ? projectedProfit - currentProfit : null);
      const turnoverLoss = toNumber(raw.turnover_loss) ??
        (currentHc !== null && projectedHc !== null ? Math.max(0, currentHc - projectedHc) : null);
      const hiringGain = toNumber(raw.hiring_gain) ??
        (currentHc !== null && projectedHc !== null ? Math.max(0, projectedHc - currentHc) : null);
      const costChange = toNumber(raw.cost_change);
      if (projectedHc === null && profitImpact === null && turnoverLoss === null && hiringGain === null && costChange === null) {
        setResult({ error: 'Respons simulasi tidak memuat angka hasil.' });
        return;
      }
      setResult({
        scenario: selectedScenario,
        params: { ...params },
        result: {
          current_hc: currentHc,
          new_hc: projectedHc,
          turnover_loss: turnoverLoss,
          hiring_gain: hiringGain,
          cost_change: costChange,
          profit_impact: profitImpact,
          roi_pct: toNumber(raw.roi_pct),
        },
        headline: data.msg || 'Simulasi selesai',
      });
    } catch (e) {
      setResult({ error: e instanceof Error ? e.message : 'Gagal menjalankan simulasi' });
    } finally {
      setSimulating(false);
    }
  };

  const applyPreset = (preset: { name: string; turnover: number; hiring: number; budget: number; kpi: number }) => {
    setParams({ turnover: preset.turnover, hiring: preset.hiring, budget: preset.budget, kpi: preset.kpi });
    setSelectedScenario(preset.name);
  };

  const resultObj = (result?.result as Record<string, unknown> | undefined) || {};
  const newHc = toNumber(resultObj.new_hc);
  const turnoverLoss = toNumber(resultObj.turnover_loss);
  const hiringGain = toNumber(resultObj.hiring_gain);
  const costChange = toNumber(resultObj.cost_change);
  const profitImpact = toNumber(resultObj.profit_impact);

  return (
    <PageLayout title="🧪 Workforce Simulation" subtitle={nrp ? `NRP ${nrp}` : undefined}>
      <div className="space-y-4">
        {/* Preset Scenarios */}
        <GlassCard className="p-4">
          <p className="text-white font-semibold text-sm mb-3">⚡ Quick Scenarios</p>
          <div className="grid grid-cols-2 gap-2">
            {PRESET_SCENARIOS.map((p) => (
              <button
                key={p.name}
                onClick={() => applyPreset(p)}
                className={`p-3 rounded-xl text-left transition-all ${
                  selectedScenario === p.name
                    ? 'bg-blue-500/20 border border-blue-500/30'
                    : 'bg-slate-800/50 hover:bg-slate-800'
                }`}
              >
                <p className="text-white text-xs font-semibold">{p.name}</p>
                <p className="text-slate-400 text-[11px]">
                  TO: {p.turnover > 0 ? '+' : ''}{p.turnover}% | Hire: {p.hiring > 0 ? '+' : ''}{p.hiring}%
                </p>
              </button>
            ))}
          </div>
        </GlassCard>

        {/* Custom Parameters */}
        <GlassCard className="p-4">
          <p className="text-white font-semibold text-sm mb-3">🎛️ Custom Parameters</p>
          <div className="space-y-3">
            {[
              { key: 'turnover', label: '🔄 Turnover Change (%)', min: -50, max: 50 },
              { key: 'hiring', label: '👥 Hiring Change (%)', min: -50, max: 100 },
              { key: 'budget', label: '💰 Budget Change (%)', min: -50, max: 50 },
              { key: 'kpi', label: '📊 KPI Change (%)', min: -30, max: 30 },
            ].map((p) => (
              <div key={p.key}>
                <div className="flex items-center justify-between mb-1">
                  <label htmlFor={`sim-${p.key}`} className="text-xs text-slate-400">{p.label}</label>
                  <span className={`text-xs font-mono ${params[p.key] > 0 ? 'text-green-400' : params[p.key] < 0 ? 'text-red-400' : 'text-slate-400'}`}>
                    {params[p.key] > 0 ? '+' : ''}{params[p.key]}%
                  </span>
                </div>
                <input
                  id={`sim-${p.key}`}
                  type="range"
                  min={p.min}
                  max={p.max}
                  value={params[p.key]}
                  onChange={(e) => setParams({ ...params, [p.key]: parseInt(e.target.value) })}
                  className="w-full h-2 bg-slate-700 rounded-lg appearance-none cursor-pointer accent-blue-500"
                />
              </div>
            ))}
          </div>
          <Button onClick={runSimulation} className="w-full mt-4" disabled={simulating}>
            {simulating ? '⏳ Mensimulasikan...' : '🧪 Jalankan Simulasi'}
          </Button>
        </GlassCard>

        {/* Results */}
        {result && !result.error && (
          <GlassCard className="p-4">
            <p className="text-white font-semibold text-sm mb-3">📊 Hasil Simulasi</p>
            <p className="text-slate-300 text-xs mb-3">{String(result.headline)}</p>
            <div className="grid grid-cols-2 gap-3">
              <StatItem label="Headcount" value={newHc === null ? '-' : newHc} color="blue" />
              <StatItem label="Turnover Loss" value={turnoverLoss === null ? '-' : turnoverLoss} color="red" />
              <StatItem label="Hiring Gain" value={hiringGain === null ? '-' : hiringGain} color="green" />
              <StatItem
                label="Cost Change"
                value={costChange === null ? '-' : `Rp ${(costChange / 1000000).toFixed(1)}M`}
                color={costChange === null ? 'blue' : costChange > 0 ? 'red' : 'green'}
              />
            </div>
            {profitImpact === null ? (
              <p className="mt-3 text-xs text-slate-400 text-center">Dampak profit tidak tersedia dari server.</p>
            ) : (
              <div className="mt-3 bg-slate-800/50 rounded-lg p-3 text-center">
                <p className={`text-2xl font-bold ${profitImpact >= 0 ? 'text-green-400' : 'text-red-400'}`}>
                  {profitImpact >= 0 ? '+' : ''}Rp {(profitImpact / 1000000).toFixed(1)}M
                </p>
                <p className="text-xs text-slate-400">Profit Impact (est.)</p>
              </div>
            )}
          </GlassCard>
        )}

        {result?.error && (
          <GlassCard className="p-4 border-red-500/30">
            <p className="text-red-400 text-sm">⚠️ {result.error}</p>
          </GlassCard>
        )}

        {/* History */}
        {simulations.length > 0 ? (
          <GlassCard className="p-4">
            <p className="text-white font-semibold text-sm mb-3">📋 Riwayat Simulasi</p>
            <div className="space-y-2">
              {simulations.map((sim) => (
                <div key={sim.id} className="bg-slate-800/30 rounded-lg p-2">
                  <p className="text-white text-xs">{sim.scenario_name || sim.scenario || sim.id}</p>
                  <p className="text-slate-500 text-[11px]">{sim.created_at ? new Date(sim.created_at).toLocaleString('id-ID') : '-'}</p>
                </div>
              ))}
            </div>
          </GlassCard>
        ) : !loading ? (
          <EmptyState icon="🧪" title="Belum ada riwayat simulasi" subtitle="Riwayat simulasi akan muncul setelah simulasi dijalankan." />
        ) : null}

        {loading && <LoadingSpinner />}
      </div>
    </PageLayout>
  );
}
