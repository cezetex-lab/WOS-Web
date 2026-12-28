// EmergencyProcedures.tsx — Mining Emergency Procedures & Contacts
import { GlassCard, SectionHeader, EmptyState } from '@/lib/design-system';

export default function EmergencyProcedures() {
  return (
    <div className="min-h-screen bg-gradient-to-b from-slate-900 via-slate-800 to-slate-900 pb-24">
      <div className="max-w-7xl mx-auto px-4 py-4">
        <h1 className="text-xl font-bold text-white mb-1">🚨 Emergency Procedures</h1>
        <p className="text-xs text-slate-400 mb-4">Prosedur darurat & kontak penting tambang</p>

        <GlassCard className="p-4 mb-4 border border-amber-500/30">
          <div className="text-center">
            <div className="text-3xl mb-2">🆘</div>
            <div className="text-sm font-bold text-amber-300 mb-1">Kontak darurat belum tersedia</div>
            <p className="text-xs text-slate-400">
              Nomor contoh tidak ditampilkan. Hubungi kanal darurat resmi perusahaan atau layanan darurat setempat.
            </p>
          </div>
        </GlassCard>

        <SectionHeader title="📋 Prosedur Darurat" />
        <EmptyState
          icon="🚨"
          title="Data prosedur darurat belum tersedia"
          subtitle="Prosedur resmi belum dikonfigurasi di sistem."
        />

        <SectionHeader title="📞 Kontak Darurat" />
        <EmptyState
          icon="📞"
          title="Kontak darurat belum dikonfigurasi"
          subtitle="Kontak resmi belum tersedia di data perusahaan."
        />
      </div>
    </div>
  );
}
