// WorkerActivities.tsx — Riwayat aktivitas terkini karyawan
import { requireNrp } from '@/lib/supabase-browser';
import React, { useState, useEffect, useCallback } from 'react';
import { rpc } from '@/lib/supabase-browser';
import { PageLayout, GlassCard, MetricCard, Badge, LoadingSpinner, EmptyState, Tabs } from '@/lib/design-system';

export default function WorkerActivities() {
  const [loading, setLoading] = useState(true);
  const [data, setData] = useState<any[]>([]);
  const [tab, setTab] = useState('all');

    const nrp = requireNrp();

  const fetchData = useCallback(async () => {
    setLoading(true);
    try {
      const result = await rpc('get_worker_activities', { p_nrp: nrp });
      setData(Array.isArray(result) ? result : result?.data || []);
    } catch (e) { }
    setLoading(false);
  }, [nrp]);

  useEffect(() => { fetchData(); }, [fetchData]);

  const types = [...new Set(data.map(r => r.type || r.action_type || r.action || 'Other'))];
  const filtered = tab === 'all' ? data : data.filter(r => (r.type || r.action_type || r.action || 'Other') === tab);

  const getActionIcon = (type: string) => {
    const icons: Record<string, string> = { login: '🔑', logout: '🚪', leave: '🌴', overtime: '⏰', training: '📚', request: '📝', attendance: '📍', task: '✅', profile: '👤' };
    return icons[(type || '').toLowerCase()] || '📋';
  };

  if (loading) return <PageLayout backTo="/worker" title="Aktivitas"><LoadingSpinner text="Memuat aktivitas..." /></PageLayout>;

  return (
    <PageLayout backTo="/worker" title="📋 Aktivitas Saya" subtitle={`${data.length} aktivitas tercatat`}>
      <div className="grid grid-cols-3 gap-3 mb-6">
        <MetricCard icon="📋" value={data.length} label="Total Aktivitas" color="blue" />
        <MetricCard icon="📅" value={new Set(data.map(r => (r.created_at || r.timestamp) ? new Date(r.created_at || r.timestamp).toLocaleDateString('id-ID') : '')).size} label="Hari Aktif" color="green" />
        <MetricCard icon="🏷️" value={types.length} label="Tipe Aktivitas" color="teal" />
      </div>

      {types.length > 1 && (
        <div className="mb-4">
          <Tabs tabs={[{ id: 'all', label: 'Semua', count: data.length }, ...types.map(t => ({ id: t, label: t, count: data.filter(r => (r.type || r.action_type || r.action || 'Other') === t).length }))]} active={tab} onChange={setTab} />
        </div>
      )}

      <GlassCard accent="blue">
        <div className="space-y-1">
          {filtered.slice(0, 50).map((row, i) => (
            <div key={i} className="flex items-start gap-3 py-3 border-b border-white/5 last:border-0">
              <span className="text-xl mt-0.5">{getActionIcon(row.type || row.action_type || row.action)}</span>
              <div className="flex-1 min-w-0">
                <div className="flex items-center gap-2">
                  <p className="text-sm font-semibold text-white truncate">{row.action || row.description || row.type || 'Aktivitas'}</p>
                  {row.type && <Badge status={row.type} type="info" />}
                </div>
                {(row.details || row.detail) && <p className="text-xs text-slate-400 mt-1 truncate">{row.details || row.detail}</p>}
                <p className="text-[11px] text-slate-500 mt-1">{row.created_at || row.timestamp ? new Date(row.created_at || row.timestamp).toLocaleString('id-ID') : '-'}</p>
              </div>
            </div>
          ))}
          {filtered.length === 0 && <EmptyState title="Belum ada aktivitas" subtitle="Aktivitas akan tercatat saat Anda menggunakan sistem" icon="📋" />}
        </div>
      </GlassCard>
    </PageLayout>
  );
}
