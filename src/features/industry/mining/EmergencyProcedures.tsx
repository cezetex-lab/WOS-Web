// EmergencyProcedures.tsx — Mining Emergency Procedures & Contacts
import { useEffect, useState, type FormEvent } from 'react';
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
  const [canEdit, setCanEdit] = useState(false);
  const [editingCode, setEditingCode] = useState<string | null>(null);
  const [contactDraft, setContactDraft] = useState('');
  const [saving, setSaving] = useState(false);
  const [saveMessage, setSaveMessage] = useState<string | null>(null);
  const [saveError, setSaveError] = useState<string | null>(null);

  useEffect(() => {
    const u = getSession();
    if (!u) { window.location.href = '/'; return; }
    setCanEdit(u.entry === 'admin' || u.entry === 'owner' || (u.role_level ?? 0) >= 4);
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

  async function saveContact(e: FormEvent, code: string) {
    e.preventDefault();
    if (saving) return;
    setSaving(true);
    setSaveError(null);
    setSaveMessage(null);
    try {
      const r = await rpc<{ ok?: boolean; code?: string; contact?: string | null; msg?: string }>(
        'admin_update_emergency_contact',
        { p_code: code, p_contact: contactDraft },
      );
      if (isRpcError(r) || !r?.ok) {
        setSaveError((isRpcError(r) ? r.msg : r?.msg) || 'Gagal menyimpan kontak.');
      } else {
        const next = r.contact ?? null;
        setProcedures((prev) => prev.map((x) => (x.code === code ? { ...x, contact: next } : x)));
        setEditingCode(null);
        setContactDraft('');
        setSaveMessage(`Kontak ${code} disimpan.`);
      }
    } catch (err) {
      setSaveError(err instanceof Error ? err.message : 'Gagal menyimpan kontak.');
    } finally {
      setSaving(false);
    }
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
        {saveMessage && (
          <GlassCard className="p-3 mb-3 border border-teal-500/30">
            <p className="text-xs text-teal-300">{saveMessage}</p>
          </GlassCard>
        )}
        {saveError && (
          <GlassCard className="p-3 mb-3 border border-red-500/30">
            <p className="text-xs text-red-300">{saveError}</p>
          </GlassCard>
        )}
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
              const code = String(p.code || '');
              const steps = String(p.steps || '').split('\n').map((s) => s.trim()).filter(Boolean);
              const sev = String(p.severity || 'HIGH').toUpperCase();
              return (
                <GlassCard key={code || p.id} className="p-4">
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
                    <span>📞 {p.contact || 'belum diisi — hubungi HSE/atasan shift'}</span>
                    <span>🧯 Drill terakhir: {p.last_drill ? new Date(p.last_drill).toLocaleDateString('id-ID') : 'belum ada catatan'}</span>
                  </div>
                  {canEdit && code && (
                    <div className="mt-2 border-t border-white/5 pt-2">
                      {editingCode === code ? (
                        <form onSubmit={(e) => void saveContact(e, code)} className="space-y-2">
                          <label htmlFor={`contact-${code}`} className="block text-[11px] text-slate-400">
                            Kontak darurat internal perusahaan
                          </label>
                          <input
                            id={`contact-${code}`}
                            type="text"
                            value={contactDraft}
                            onChange={(e) => setContactDraft(e.target.value)}
                            placeholder="Isi kontak resmi perusahaan (nomor/kanal internal) — jangan dikarang"
                            className="w-full rounded-lg border border-white/10 bg-slate-900/70 px-3 py-2 text-xs text-white placeholder:text-slate-500 focus:border-teal-400 focus:outline-none"
                            disabled={saving}
                          />
                          <div className="flex gap-2">
                            <button
                              type="submit"
                              disabled={saving}
                              className="rounded-lg bg-teal-500 px-3 py-1.5 text-xs font-bold text-slate-900 hover:bg-teal-400 disabled:opacity-50"
                            >
                              {saving ? 'Menyimpan...' : 'Simpan'}
                            </button>
                            <button
                              type="button"
                              disabled={saving}
                              onClick={() => { setEditingCode(null); setContactDraft(''); }}
                              className="rounded-lg bg-slate-700 px-3 py-1.5 text-xs text-slate-300 hover:bg-slate-600 disabled:opacity-50"
                            >
                              Batal
                            </button>
                          </div>
                        </form>
                      ) : (
                        <button
                          type="button"
                          onClick={() => {
                            setEditingCode(code);
                            setContactDraft(p.contact || '');
                            setSaveError(null);
                            setSaveMessage(null);
                          }}
                          className="rounded-lg bg-slate-700 px-3 py-1.5 text-xs text-slate-300 hover:bg-slate-600"
                        >
                          Edit kontak
                        </button>
                      )}
                    </div>
                  )}
                </GlassCard>
              );
            })}
          </div>
        )}
      </div>
    </div>
  );
}
