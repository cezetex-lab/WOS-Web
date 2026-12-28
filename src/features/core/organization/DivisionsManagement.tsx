// DivisionsManagement.tsx — Manajemen Divisi & Departemen
import React, { useState, useEffect, useCallback } from 'react';
import { rpc } from '@/lib/supabase-browser';
import { PageLayout, GlassCard, MetricCard, DataTable, Badge, Button, LoadingSpinner, EmptyState, Avatar } from '@/lib/design-system';
import useAdminAuth from '@/hooks/useAdminAuth';

interface DivisionRow {
  divisi?: string;
  headcount?: number;
  [key: string]: unknown;
}

interface DivisionSummary {
  name: string;
  employees: number;
}

export default function DivisionsManagement() {
  useAdminAuth(["admin_pusat"]);
  const [loading, setLoading] = useState(true);
  const [data, setData] = useState<DivisionRow[]>([]);
  const [selected, setSelected] = useState<string | null>(null);
  const [view, setView] = useState('list'); // list | tree

  const fetchData = useCallback(async () => {
    setLoading(true);
    try {
      const result = await rpc('admin_get_divisions') as DivisionRow[] | { data?: DivisionRow[] };
      setData(Array.isArray(result) ? result : result?.data ?? []);
    } catch (e) { }
    setLoading(false);
    // eslint-disable-next-line react-hooks/exhaustive-deps -- rpc is stable; data is only set, not read
  }, []);

  useEffect(() => { fetchData(); }, [fetchData]);

  // Group by divisi
  const divisions = React.useMemo<DivisionSummary[]>(() => {
    const map: Record<string, { name: string; employees: number }> = {};
    data.forEach(row => {
      const div = row.divisi || 'Unknown';
      if (!map[div]) map[div] = { name: div, employees: 0 };
      map[div].employees += Number(row.headcount ?? 0);
    });
    return Object.values(map);
  }, [data]);

  const columns = [
    { key: 'divisi', label: 'Divisi', render: (v: unknown) => <span className="text-sm font-semibold text-white">{(v as string) || '-'}</span> },
    { key: 'headcount', label: 'Jumlah Karyawan', render: (v: unknown) => <span className="text-xs text-slate-300">{String(v ?? '-')}</span> },



  ];

  const statCards: Array<{ icon: string; value: number; label: string; color: 'blue' | 'green' | 'teal' }> = [
    { icon: '📂', value: divisions.length, label: 'Total Divisi', color: 'blue' },
    { icon: '👥', value: divisions.reduce((s: number, d: DivisionSummary) => s + d.employees, 0), label: 'Total Karyawan', color: 'green' },
    { icon: '🏛️', value: divisions.length ? Math.round(divisions.reduce((s: number, d: DivisionSummary) => s + d.employees, 0) / divisions.length) : 0, label: 'Rata-rata/Divisi', color: 'teal' },
  ];

  if (loading) return <PageLayout backTo="/admin" title="Divisi" subtitle="Manajemen divisi & departemen"><LoadingSpinner text="Memuat data divisi..." /></PageLayout>;

  return (
    <PageLayout backTo="/admin" title="📂 Divisi" subtitle={`${divisions.length} divisi, ${data.length} karyawan`}>
      <div className="grid grid-cols-3 gap-3 mb-6">
        {statCards.map((s, i) => <MetricCard key={i} {...s} />)}
      </div>

      {/* Division Cards */}
      <div className="grid grid-cols-1 md:grid-cols-2 gap-3 mb-6">
        {divisions.map((div, i) => (
          <div key={i} className="cursor-pointer hover:border-blue-500/30 transition-all" onClick={() => setSelected(selected === div.name ? null : div.name)}>
          <GlassCard accent="blue">
            <div className="flex items-center justify-between">
              <div>
                <h3 className="text-sm font-bold text-white">📂 {div.name}</h3>
                <p className="text-xs text-slate-400 mt-1">{div.employees} karyawan</p>
              </div>
              <span className="text-2xl font-bold text-blue-400">{div.employees}</span>
            </div>
          </GlassCard>
          </div>
        ))}
      </div>

      <GlassCard accent="blue">
        <h3 className="text-sm font-bold text-white mb-3">📋 Rekap per Divisi</h3>
        <DataTable columns={columns} data={selected ? data.filter(d => d.divisi === selected) : data} searchPlaceholder="Cari divisi/karyawan..." onRowClick={(row: DivisionRow) => setSelected(row.divisi as string)} emptyMessage="Tidak ada data divisi" />
      </GlassCard>
    </PageLayout>
  );
}
