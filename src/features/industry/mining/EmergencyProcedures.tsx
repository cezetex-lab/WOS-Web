// EmergencyProcedures.tsx — Mining Emergency Procedures & Contacts
import { useEffect, useState } from 'react';
import { rpc, getSession, isRpcError } from '@/lib/supabase-browser';
import { GlassCard, SectionHeader, EmptyState, LoadingSpinner } from '@/lib/design-system';

interface EmergencyProcedure {
  id?: number;
  code?: string | null;
  title?: string | null;
  category?: string | null;
  severity?: string | null;
  steps?: string | null;
  contact?: string | null;
  last_drill?: string | null;
}

const PUBLIC_CONTACTS = [
  { number: '112', label: 'Darurat nasional', desc: 'Polisi, pemadam, medis' },
  { number: '119', label: 'Layanan medis', desc: 'Ambulans / gawat darurat' },
  { number: '113', label: 'Pemadam kebakaran', desc: 'Kebakaran & penyelamatan' },
  { number: '110', label: 'Polisi', desc: 'Keamanan & ketertiban' },
  { number: '115', label: 'SAR / Basarnas', desc: 'Pencarian & penyelamatan' },
];

const SEVERITY_STYLE: Record<string, string> = {
  CRITICAL: 'bg-red-500/20 text-red-300 border-red-500/30',
  HIGH: 'bg-orange-500/20 text-orange-300 border-orange-500/30',
  MEDIUM: 'bg-amber-500/20 text-amber-300 border-amber-500/30',
};

export default function EmergencyProcedures() {
  const [loading, setLoading] = useState(true);
  const [procedures, setProcedures] = useState<EmergencyProcedure[]>([]);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    const u = getSession();
    if (!u) { window.location.href = '/'; return; }
    void loadData();
  }, []);

  async function loadData() {
    setLoading(true);
    setError(null);
    try {
      const r = await rpc<{ ok?: boolean; data?: EmergencyProcedure[]; msg?: string }>('get_emergency_procedures', {});
      if (isRpcError(r) || !r?.ok) {
        setProcedures([]);
        setError((isRpcError(r) ? r.msg : r?.msg) || 'Gagal memuat prosedur darurat.');
      } else {
        setProcedures(Array.isArray(r.data) ? r.data : []);
      }
    } catch (e) {
      setProcedures([]);
      setError(e instanceof Error ? e.message : 'Gagal memuat prosedur darurat.');
    }
    setLoading(false);
  }

  if (loading) {
    return <div className="min-h-screen bg-gradient-to-b from-slate-900 via-slate-800 to-slate-900 flex items-center justify-center"><LoadingSpinner text="Memuat prosedur darurat..." /></div>;
  }

  return (
    <div className="min-h-screen bg-gradient-to-b from-slate-900 via-slate-800 to-slate-900 pb-24">
      <div className="max-w-7xl mx-auto px-4 py-4">
        <h1 className="text-xl font-bold text-white mb-1">🚨 Emergency Procedures</h1>
        <p className="text-xs text-slate-400 mb-4">Prosedur darurat & kontak penting tambang</p>

        <GlassCard className="p-4 mb-4 border border-red-500/30">
          <div className="flex items-start gap-3">
            <div className="text-3xl">🆘</div>
            <div>
              <div className="text-sm font-bold text-red-300 mb-1">Dalam keadaan darurat, hubungi 112</div>
              <p className="text-xs text-slate-400">
                Nomor di bawah adalah layanan darurat publik Indonesia. Kontak internal perusahaan mengikuti SOP HSE dan instruksi atasan shift setempat.
              </p>
            </div>
          </div>
        </GlassCard>

        <SectionHeader title="📞 Kontak Darurat" />
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-3 mb-6">
          {PUBLIC_CONTACTS.map((c) => (
            <a key={c.number} href={`tel:${c.number}`} className="block">
              <GlassCard className="p-4 hover:border-teal-400/40 transition-all">
                <div className="flex items-center justify-between gap-2">
                  <div>
                    <div className="text-xs text-slate-400">{c.label}</div>
                    <div className="text-lg font-bold text-white">{c.number}</div>
                    <div className="text-[11px] text-slate-500">{c.desc}</div>
                  </div>
                  <span className="text-2xl">📞</span>
                </div>
              </GlassCard>
            </a>
          ))}
        </div>

        <SectionHeader title="📋 Prosedur Darurat" />
        {error && (
          <GlassCard className="p-4 mb-4 border border-red-500/30">
            <p className="text-xs text-red-300">{error}</p>
          </GlassCard>
        )}
        {!error && procedures.length === 0 ? (
          <EmptyState icon="🚨" title="Data prosedur darurat belum tersedia" subtitle="Prosedur resmi belum dikonfigurasi di sistem." />
        ) : (
          <div className="space-y-3">
            {procedures.map((p) => {
              const steps = String(p.steps || '').split('\n').map((s) => s.trim()).filter(Boolean);
              const sev = String(p.severity || 'HIGH').toUpperCase();
              return (
                <GlassCard key={p.code || p.id} className="p-4">
                  <div className="flex flex-wrap items-start justify-between gap-2 mb-2">
                    <div>
                      <div className="text-[11px] font-mono text-slate-500">{p.code} · {p.category || 'SAFETY'}</div>
                      <h2 className="text-sm font-bold text-white">{p.title}</h2>
                    </div>
                    <span className={`text-[10px] font-bold px-2 py-0.5 rounded border ${SEVERITY_STYLE[sev] || SEVERITY_STYLE.HIGH}`}>{sev}</span>
                  </div>
                  {steps.length > 0 && (
                    <ol className="space-y-1 mb-3">
                      {steps.map((line, i) => (
                        <li key={i} className="text-xs text-slate-300">{line}</li>
                      ))}
                    </ol>
                  )}
                  <div className="flex flex-wrap items-center justify-between gap-2 text-[11px] text-slate-400 border-t border-white/5 pt-2">
                    <span>📞 {p.contact || '112 (darurat)'}</span>
                    <span>🧯 Drill terakhir: {p.last_drill ? new Date(p.last_drill).toLocaleDateString('id-ID') : 'belum ada catatan'}</span>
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
