// SimperPage.tsx — Mining SIMPER (Surat Izin Masuk Pertambangan)
import { useState, useEffect } from 'react';
import { rpc, getSession, isRpcError } from '@/lib/supabase-browser';
import { GlassCard, Badge, LoadingSpinner, EmptyState } from '@/lib/design-system';

const ZONE_COLORS: Record<string, string> = { 'PIT-1': 'red', 'PIT-2': 'orange', 'PIT-3': 'yellow', 'WORKSHOP': 'blue', 'OFFICE': 'slate', 'CRUSHER': 'purple', 'HAUL ROAD': 'teal' };

interface SimperRow {
  id?: string | number | null;
  nrp?: string | null;
  zone?: string | null;
  purpose?: string | null;
  status?: string | null;
  valid_until?: string | null;
  issued_by?: string | null;
}

export default function SimperPage() {
  const [user, setUser] = useState<{ nrp?: string } | null>(null);
  const [loading, setLoading] = useState(true);
  const [permits, setPermits] = useState<SimperRow[]>([]);
  const [error, setError] = useState<string | null>(null);
  const [tab, setTab] = useState('active');
  const [zone, setZone] = useState('PIT-1');
  const [purpose, setPurpose] = useState('');
  const [submitting, setSubmitting] = useState(false);
  const [submitMsg, setSubmitMsg] = useState<string | null>(null);
  const [submitError, setSubmitError] = useState<string | null>(null);

  useEffect(() => {
    const u = getSession();
    if (!u) { window.location.href = '/'; return; }
    setUser(u);
    loadData(u.nrp);
  }, []);

  async function loadData(nrp: string) {
    setLoading(true);
    setError(null);
    try {
      const r = await rpc<{ ok?: boolean; data?: SimperRow[]; msg?: string }>('get_simper_list', { p_nrp: nrp });
      if (isRpcError(r) || !r?.ok) {
        setPermits([]);
        setError((isRpcError(r) ? r.msg : r?.msg) || 'Gagal memuat data SIMPER.');
      } else {
        setPermits(Array.isArray(r.data) ? r.data : []);
      }
    } catch (e) {
      setPermits([]);
      setError(e instanceof Error ? e.message : 'Gagal memuat data SIMPER.');
    }
    setLoading(false);
  }

  async function handleSubmit(e: React.FormEvent) {
    e.preventDefault();
    if (!user?.nrp || submitting) return;
    const cleanPurpose = purpose.trim();
    if (cleanPurpose.length < 3) {
      setSubmitError('Tujuan wajib diisi minimal 3 karakter.');
      setSubmitMsg(null);
      return;
    }
    setSubmitting(true);
    setSubmitError(null);
    setSubmitMsg(null);
    try {
      const r = await rpc<{ ok?: boolean; msg?: string }>('create_simper_request', { p_zone: zone, p_purpose: cleanPurpose });
      if (isRpcError(r) || !r?.ok) {
        setSubmitError((isRpcError(r) ? r.msg : r?.msg) || 'Gagal mengirim permohonan SIMPER.');
      } else {
        setPurpose('');
        setSubmitMsg(r.msg || 'Permohonan SIMPER berhasil dikirim.');
        await loadData(user.nrp);
      }
    } catch (err) {
      setSubmitError(err instanceof Error ? err.message : 'Gagal mengirim permohonan SIMPER.');
    }
    setSubmitting(false);
  }

  if (loading) return <div className="min-h-screen bg-gradient-to-b from-slate-900 via-slate-800 to-slate-900 flex items-center justify-center"><LoadingSpinner text="Memuat SIMPER..." /></div>;

  const activePermits = permits.filter(p => p.status === 'ACTIVE');
  const expiredPermits = permits.filter(p => p.status !== 'ACTIVE');

  return (
    <div className="min-h-screen bg-gradient-to-b from-slate-900 via-slate-800 to-slate-900 pb-24">
      <div className="max-w-7xl mx-auto px-4 py-4">
        <h1 className="text-xl font-bold text-white mb-1">⛏️ SIMPER</h1>
        <p className="text-xs text-slate-400 mb-4">Surat Izin Masuk Pertambangan</p>

        {error && (
          <GlassCard className="p-3 mb-4 border border-red-500/30">
            <p className="text-xs text-red-300 mb-2">{error}</p>
            <button onClick={() => user?.nrp && loadData(user.nrp)} className="px-3 py-1.5 rounded-lg text-xs font-semibold bg-red-500/20 text-red-300 hover:bg-red-500/30">
              Muat ulang
            </button>
          </GlassCard>
        )}

        {/* Stats */}
        {(!error || permits.length > 0) && (
          <div className="grid grid-cols-3 gap-2 mb-4">
            <GlassCard className="text-center p-3">
              <div className="text-2xl font-bold text-emerald-400">{activePermits.length}</div>
              <div className="text-[11px] text-slate-400">Aktif</div>
            </GlassCard>
            <GlassCard className="text-center p-3">
              <div className="text-2xl font-bold text-red-400">{expiredPermits.length}</div>
              <div className="text-[11px] text-slate-400">Expired</div>
            </GlassCard>
            <GlassCard className="text-center p-3">
              <div className="text-2xl font-bold text-blue-400">{new Set(permits.map(p => p.zone).filter(Boolean)).size}</div>
              <div className="text-[11px] text-slate-400">Zones</div>
            </GlassCard>
          </div>
        )}

        {/* Tabs */}
        {permits.length > 0 && (
          <div className="flex gap-2 mb-4">
            {['active', 'expired', 'all'].map(t => (
              <button key={t} onClick={() => setTab(t)} className={`px-3 py-1.5 rounded-lg text-xs font-semibold transition-all ${tab === t ? 'bg-teal-500/20 text-teal-400' : 'bg-white/5 text-slate-400 hover:text-white'}`}>
                {t === 'active' ? '✅ Aktif' : t === 'expired' ? '❌ Expired' : '📋 Semua'} ({t === 'active' ? activePermits.length : t === 'expired' ? expiredPermits.length : permits.length})
              </button>
            ))}
          </div>
        )}

        {/* Permit List */}
        <div className="space-y-2">
          {(tab === 'active' ? activePermits : tab === 'expired' ? expiredPermits : permits).map((p, i) => (
            <GlassCard key={i} className="p-3">
              <div className="flex items-center justify-between mb-2">
                <div className="flex items-center gap-2">
                  <span className="text-sm font-bold text-white">{p.id ?? '-'}</span>
                  <Badge status={p.status === 'ACTIVE' ? 'Approved' : 'Rejected'} type={p.status === 'ACTIVE' ? 'success' : 'danger'} />
                </div>
                <span className={`px-2 py-0.5 rounded text-[11px] font-bold bg-${ZONE_COLORS[p.zone || ''] || 'slate'}-500/20 text-${ZONE_COLORS[p.zone || ''] || 'slate'}-400`}>
                  {p.zone || '-'}
                </span>
              </div>
              <p className="text-xs text-slate-300 mb-1">📌 {p.purpose || '-'}</p>
              <div className="flex justify-between text-[11px] text-slate-500">
                <span>Issued: {p.issued_by || '-'}</span>
                <span>Valid until: {p.valid_until || '-'}</span>
              </div>
            </GlassCard>
          ))}
        </div>

        {permits.length === 0 && (
          <EmptyState
            icon="⛏️"
            title={error ? 'Data SIMPER tidak dapat dimuat' : 'Belum ada SIMPER'}
            subtitle={error ? 'Coba muat ulang setelah koneksi stabil.' : 'Ajukan SIMPER baru melalui form di bawah'}
          />
        )}

        {/* Request New SIMPER */}
        <GlassCard title="📝 Ajukan SIMPER Baru" icon="📝" accent="blue" className="mt-4">
          <form className="space-y-3" onSubmit={handleSubmit}>
            <div>
              <label htmlFor="simper-zone" className="text-xs text-slate-400 mb-1 block">Zona Tujuan</label>
              <select id="simper-zone" value={zone} onChange={(e) => setZone(e.target.value)} className="w-full bg-slate-800/50 border border-white/10 rounded-lg px-3 py-2 text-sm text-white">
                <option value="PIT-1">PIT-1</option><option value="PIT-2">PIT-2</option><option value="PIT-3">PIT-3</option>
                <option value="CRUSHER">CRUSHER</option><option value="HAUL ROAD">HAUL ROAD</option><option value="WORKSHOP">WORKSHOP</option><option value="OFFICE">OFFICE</option>
              </select>
            </div>
            <div>
              <label htmlFor="simper-purpose" className="text-xs text-slate-400 mb-1 block">Tujuan</label>
              <input id="simper-purpose" value={purpose} onChange={(e) => setPurpose(e.target.value)} maxLength={500} className="w-full bg-slate-800/50 border border-white/10 rounded-lg px-3 py-2 text-sm text-white" placeholder="Contoh: Operasi excavator, Maintenance, dll" />
            </div>
            {submitError && <p className="text-xs text-red-300">{submitError}</p>}
            {submitMsg && <p className="text-xs text-emerald-300">{submitMsg}</p>}
            <button type="submit" disabled={submitting || purpose.trim().length < 3} className="w-full py-2 rounded-lg bg-teal-500/20 text-teal-400 text-sm font-bold hover:bg-teal-500/30 transition-all disabled:opacity-50 disabled:cursor-not-allowed">
              {submitting ? '⏳ Mengirim...' : '📤 Kirim Permohonan'}
            </button>
          </form>
        </GlassCard>
      </div>
    </div>
  );
}
