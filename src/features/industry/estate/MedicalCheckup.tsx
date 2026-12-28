// MedicalCheckup.tsx — Estate Medical (Puskesmas Kebun)
import { useState, useEffect, useCallback } from 'react';
import { rpc, isRpcError } from '@/lib/supabase-browser';
import { GlassCard, Badge, LoadingSpinner, EmptyState } from '@/lib/design-system';

interface MedicalRow {
  nrp?: string;
  checkup_date?: string;
  result?: string | null;
  expiry_date?: string | null;
}

const today = () => new Date().toISOString().slice(0, 10);

export default function MedicalCheckup() {
  const [loading, setLoading] = useState(true);
  const [records, setRecords] = useState<MedicalRow[]>([]);
  const [error, setError] = useState<string | null>(null);

  const loadData = useCallback(async () => {
    setLoading(true);
    setError(null);
    try {
      const r = await rpc<{ ok?: boolean; data?: MedicalRow[]; msg?: string }>('get_medical_checkup', { p_nrp: null });
      if (isRpcError(r) || !r?.ok) {
        setRecords([]);
        setError((isRpcError(r) ? r.msg : r?.msg) || 'Gagal memuat data medical checkup.');
      } else {
        setRecords(Array.isArray(r.data) ? r.data : []);
      }
    } catch (e) {
      setRecords([]);
      setError(e instanceof Error ? e.message : 'Gagal memuat data medical checkup.');
    }
    setLoading(false);
  }, []);

  useEffect(() => { loadData(); }, [loadData]);

  if (loading) return <div className="min-h-screen bg-gradient-to-b from-slate-900 via-slate-800 to-slate-900 flex items-center justify-center"><LoadingSpinner text="Memuat data medical..." /></div>;

  const now = today();
  const expiryOf = (r: MedicalRow) => (typeof r.expiry_date === 'string' && r.expiry_date ? r.expiry_date.slice(0, 10) : null);
  const withExpiry = records.filter(r => expiryOf(r) !== null);
  const validCount = withExpiry.filter(r => (expiryOf(r) as string) >= now).length;
  const expiredCount = withExpiry.filter(r => (expiryOf(r) as string) < now).length;
  const missingExpiry = records.length - withExpiry.length;

  return (
    <div className="min-h-screen bg-gradient-to-b from-slate-900 via-slate-800 to-slate-900 pb-24">
      <div className="max-w-7xl mx-auto px-4 py-4">
        <h1 className="text-xl font-bold text-white mb-1">🚑 Puskesmas Kebun</h1>
        <p className="text-xs text-slate-400 mb-4">Medical checkup & kesehatan karyawan kebun</p>

        {error && (
          <GlassCard className="p-3 mb-4 border border-red-500/30">
            <p className="text-xs text-red-300 mb-2">{error}</p>
            <button onClick={loadData} className="px-3 py-1.5 rounded-lg text-xs font-semibold bg-red-500/20 text-red-300 hover:bg-red-500/30">
              Muat ulang
            </button>
          </GlassCard>
        )}

        <div className="grid grid-cols-3 gap-2 mb-4">
          <GlassCard className="text-center p-3"><div className="text-xl font-bold text-white">{records.length}</div><div className="text-[11px] text-slate-400">Total Pemeriksaan</div></GlassCard>
          <GlassCard className="text-center p-3"><div className="text-xl font-bold text-emerald-400">{validCount}</div><div className="text-[11px] text-slate-400">Berlaku</div></GlassCard>
          <GlassCard className="text-center p-3"><div className="text-xl font-bold text-red-400">{expiredCount}</div><div className="text-[11px] text-slate-400">Kadaluarsa</div></GlassCard>
        </div>
        {missingExpiry > 0 && (
          <p className="text-[11px] text-amber-400 mb-3">{missingExpiry} data belum memiliki tanggal kadaluarsa.</p>
        )}

        {/* Quick Actions */}
        <div className="grid grid-cols-2 gap-2 mb-4">
          <GlassCard className="p-3 text-center cursor-pointer hover:bg-white/5 transition-all">
            <div className="text-2xl mb-1">📞</div>
            <div className="text-xs font-semibold text-white">Hubungi Dokter</div>
            <div className="text-[11px] text-slate-500">ext 120</div>
          </GlassCard>
          <GlassCard className="p-3 text-center cursor-pointer hover:bg-white/5 transition-all">
            <div className="text-2xl mb-1">💊</div>
            <div className="text-xs font-semibold text-white">Ambil Obat</div>
            <div className="text-[11px] text-slate-500">Apotek kebun</div>
          </GlassCard>
        </div>

        {records.length === 0 ? (
          <EmptyState
            icon="🩺"
            title={error ? 'Data medical tidak dapat dimuat' : 'Belum ada data medical checkup'}
            subtitle={error ? 'Coba muat ulang setelah koneksi stabil.' : 'Hasil pemeriksaan akan muncul di sini.'}
          />
        ) : (
          <div className="space-y-2">
            {records.map((r, i) => {
              const expiry = expiryOf(r);
              const status = expiry === null ? null : expiry < now ? 'EXPIRED' : 'BERLAKU';
              return (
                <GlassCard key={i} className="p-3">
                  <div className="flex items-center justify-between mb-1">
                    <div className="flex items-center gap-2">
                      <span className="text-lg">🩺</span>
                      <div>
                        <span className="text-sm font-bold text-white">{r.nrp || '-'}</span>
                      </div>
                    </div>
                    <Badge
                      status={status || 'TANPA TANGGAL'}
                      type={status === 'EXPIRED' ? 'danger' : status === 'BERLAKU' ? 'success' : 'info'}
                    />
                  </div>
                  {r.result && <div className="text-[11px] text-emerald-400 bg-emerald-500/5 rounded p-1.5">✅ {r.result}</div>}
                  <div className="flex justify-between text-[11px] text-slate-500 mt-1">
                    <span>Kadaluarsa: {r.expiry_date || '-'}</span>
                    <span>📅 {r.checkup_date || '-'}</span>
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
