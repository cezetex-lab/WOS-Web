// ExportPage.tsx — Ekspor data ke Excel/CSV
import React, { useState, useCallback } from 'react';
import { rpc, isRpcError } from '@/lib/supabase-browser';
import { PageLayout, GlassCard, Button } from '@/lib/design-system';
import useAdminAuth from '@/hooks/useAdminAuth';

const EXPORT_OPTIONS = [
  { id: 'employees', label: 'Karyawan', icon: '👥', desc: 'Data master karyawan' },
  { id: 'payroll', label: 'Payroll', icon: '💰', desc: 'Slip gaji bulanan' },
  { id: 'attendance', label: 'Kehadiran', icon: '📍', desc: 'Riwayat kehadiran' },
  { id: 'performance', label: 'KPI', icon: '📊', desc: 'Skor performa' },
  { id: 'overtime', label: 'Lembur', icon: '⏰', desc: 'Pengajuan lembur' },
  { id: 'leave', label: 'Cuti', icon: '🌴', desc: 'Pengajuan cuti' },
  { id: 'training', label: 'Training', icon: '📚', desc: 'Program pelatihan' },
  { id: 'assets', label: 'Aset', icon: '🛠️', desc: 'Inventaris aset' },
  { id: 'audit_log', label: 'Audit Log', icon: '📋', desc: 'Log aktivitas' },
];

export default function ExportPage() {
  useAdminAuth(["admin_pusat", "admin_finance"]);
  const [exporting, setExporting] = useState<string | null>(null);
  const [error, setError] = useState<string | null>(null);

  const handleExport = useCallback(async (sheet: { id: string; label: string }) => {
    setExporting(sheet.id);
    setError(null);
    try {
      const result = await rpc<{ ok?: boolean; msg?: string; csv?: unknown }>('admin_export_sheet', { p_sheet: sheet.id });
      if (isRpcError(result) || result?.ok === false) {
        setError((isRpcError(result) ? result.msg : result?.msg) || 'Akses ditolak.');
        return;
      }
      if (typeof result?.csv !== 'string' || result.csv.trim() === '') {
        setError(`Ekspor "${sheet.label}" belum tersedia: server belum mengembalikan data CSV.`);
        return;
      }
      const blob = new Blob([result.csv], { type: 'text/csv;charset=utf-8' });
      const url = URL.createObjectURL(blob);
      const a = document.createElement('a');
      a.href = url;
      a.download = `insightWOS_${sheet.id}_${new Date().toISOString().slice(0, 10)}.csv`;
      a.click();
      setTimeout(() => URL.revokeObjectURL(url), 1000);
    } catch {
      setError('Export gagal. Silakan coba lagi.');
    } finally {
      setExporting(null);
    }
  }, []);

  return (
    <PageLayout backTo="/admin" title="📤 Export Data" subtitle="Ekspor data ke Excel/CSV">
      {error && (
        <GlassCard className="p-3 mb-4 border border-red-500/30">
          <p className="text-xs text-red-300">{error}</p>
        </GlassCard>
      )}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-3">
        {EXPORT_OPTIONS.map(sheet => (
          <GlassCard key={sheet.id} accent="blue" className="cursor-pointer hover:border-blue-500/30 transition-all">
            <div className="flex items-center gap-3">
              <span className="text-3xl">{sheet.icon}</span>
              <div className="flex-1">
                <h3 className="text-sm font-bold text-white">{sheet.label}</h3>
                <p className="text-xs text-slate-400">{sheet.desc}</p>
              </div>
              <Button
                size="sm"
                color="teal"
                disabled={exporting === sheet.id}
                onClick={() => handleExport(sheet)}
              >
                {exporting === sheet.id ? '⏳...' : '📤 Export'}
              </Button>
            </div>
          </GlassCard>
        ))}
      </div>
      <GlassCard accent="slate" className="mt-6">
        <p className="text-xs text-slate-400 text-center">
          📋 File akan diunduh dalam format CSV. Buka dengan Excel atau Google Sheets.
        </p>
      </GlassCard>
    </PageLayout>
  );
}
