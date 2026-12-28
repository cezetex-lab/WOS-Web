// JobSafetyAnalysis.tsx — Mining JSA (Job Safety Analysis)
import { useState, useEffect, useCallback } from 'react';
import { rpc, isRpcError } from '@/lib/supabase-browser';
import { GlassCard, Badge, LoadingSpinner, EmptyState } from '@/lib/design-system';

interface JsaRow {
  id?: string | number | null;
  job?: string | null;
  area?: string | null;
  risk_level?: string | null;
  hazards?: unknown;
  controls?: unknown;
  status?: string | null;
  prepared_by?: string | null;
  valid_date?: string | null;
}

export default function JobSafetyAnalysis() {
  const [loading, setLoading] = useState(true);
  const [jsaList, setJsaList] = useState<JsaRow[]>([]);
  const [error, setError] = useState<string | null>(null);

  const loadData = useCallback(async () => {
    setLoading(true);
    setError(null);
    try {
      const r = await rpc<{ ok?: boolean; data?: JsaRow[]; msg?: string }>('get_jsa_list', { p_nrp: null });
      if (isRpcError(r) || !r?.ok) {
        setJsaList([]);
        setError((isRpcError(r) ? r.msg : r?.msg) || 'Gagal memuat data JSA.');
      } else {
        setJsaList(Array.isArray(r.data) ? r.data : []);
      }
    } catch (e) {
      setJsaList([]);
      setError(e instanceof Error ? e.message : 'Gagal memuat data JSA.');
    }
    setLoading(false);
  }, []);

  useEffect(() => { loadData(); }, [loadData]);

  if (loading) return <div className="min-h-screen bg-gradient-to-b from-slate-900 via-slate-800 to-slate-900 flex items-center justify-center"><LoadingSpinner text="Memuat JSA..." /></div>;

  const riskColor: Record<string, string> = { LOW: 'success', MEDIUM: 'info', HIGH: 'warning', CRITICAL: 'danger' };

  return (
    <div className="min-h-screen bg-gradient-to-b from-slate-900 via-slate-800 to-slate-900 pb-24">
      <div className="max-w-7xl mx-auto px-4 py-4">
        <h1 className="text-xl font-bold text-white mb-1">📋 Job Safety Analysis</h1>
        <p className="text-xs text-slate-400 mb-4">Hazard identification & risk assessment</p>

        {error && (
          <GlassCard className="p-3 mb-4 border border-red-500/30">
            <p className="text-xs text-red-300 mb-2">{error}</p>
            <button onClick={loadData} className="px-3 py-1.5 rounded-lg text-xs font-semibold bg-red-500/20 text-red-300 hover:bg-red-500/30">
              Muat ulang
            </button>
          </GlassCard>
        )}

        {jsaList.length === 0 ? (
          <EmptyState
            icon="📋"
            title={error ? 'Data JSA tidak dapat dimuat' : 'Belum ada JSA'}
            subtitle={error ? 'Coba muat ulang setelah koneksi stabil.' : 'Dokumen JSA akan muncul setelah dibuat.'}
          />
        ) : (
          <div className="space-y-3">
            {jsaList.map((jsa, i) => {
              const hazards = Array.isArray(jsa.hazards) ? jsa.hazards : [];
              const controls = Array.isArray(jsa.controls) ? jsa.controls : [];
              return (
                <GlassCard key={i} className="p-4">
                  <div className="flex items-center justify-between mb-3">
                    <div>
                      <span className="text-sm font-bold text-white">{jsa.id || '-'}</span>
                      <span className="text-xs text-slate-500 ml-2">{jsa.area || '-'}</span>
                    </div>
                    <Badge status={jsa.risk_level || '-'} type={riskColor[jsa.risk_level || ''] || 'info'} />
                  </div>
                  <h3 className="text-sm font-semibold text-white mb-2">⚡ {jsa.job || '-'}</h3>

                  <div className="mb-3">
                    <div className="text-[11px] text-red-400 font-bold mb-1">⚠️ HAZARDS:</div>
                    {hazards.length === 0 ? (
                      <div className="text-xs text-slate-500">-</div>
                    ) : (
                      <div className="space-y-1">
                        {hazards.map((h, j) => (
                          <div key={j} className="text-xs text-slate-300 bg-red-500/5 border border-red-500/10 rounded px-2 py-1">• {String(h)}</div>
                        ))}
                      </div>
                    )}
                  </div>

                  <div className="mb-2">
                    <div className="text-[11px] text-emerald-400 font-bold mb-1">✅ CONTROLS:</div>
                    {controls.length === 0 ? (
                      <div className="text-xs text-slate-500">-</div>
                    ) : (
                      <div className="space-y-1">
                        {controls.map((c, j) => (
                          <div key={j} className="text-xs text-slate-300 bg-emerald-500/5 border border-emerald-500/10 rounded px-2 py-1">• {String(c)}</div>
                        ))}
                      </div>
                    )}
                  </div>

                  <div className="flex justify-between text-[11px] text-slate-500 mt-2 pt-2 border-t border-white/5">
                    <span>Prepared by: {jsa.prepared_by || '-'}</span>
                    <span>Valid until: {jsa.valid_date || '-'}</span>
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
