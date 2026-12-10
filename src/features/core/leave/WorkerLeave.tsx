// WorkerLeave.tsx — Worker Leave Page
import { getSession } from '@/lib/supabase-browser';
import { useRpcQuery } from '@/hooks/useRpcQuery';
import { GlassCard, Badge, LoadingSpinner, EmptyState } from '@/lib/design-system';

export default function WorkerLeave() {
  const nrp = getSession()?.nrp;

  const { data: leaveData, isLoading: l1 } = useRpcQuery<any>({
    fn: 'get_worker_leave',
    params: { p_nrp: nrp ?? '' },
    enabled: !!nrp,
    defaultValue: null,
  });

  const { data: requests, isLoading: l2 } = useRpcQuery<any[]>({
    fn: 'get_worker_requests',
    params: { p_nrp: nrp ?? '', p_type: 'CUTI' },
    enabled: !!nrp,
    defaultValue: [],
    select: (r: any) => r?.ok ? (r.data || []) : [],
  });

  const loading = l1 || l2;

  if (loading) return <div className="min-h-screen bg-gradient-to-b from-slate-900 via-slate-800 to-slate-900 flex items-center justify-center"><LoadingSpinner text="Memuat data cuti..." /></div>;

  const leaveRow = Array.isArray(leaveData?.data) ? leaveData.data[0] : (Array.isArray(leaveData) ? leaveData[0] : leaveData);
  const quota = leaveRow?.kuota_cuti || 12;
  const used = leaveRow?.cuti_terpakai || 0;
  const remaining = quota - used;
  const pct = quota > 0 ? Math.round((used / quota) * 100) : 0;

  return (
    <div className="min-h-screen bg-gradient-to-b from-slate-900 via-slate-800 to-slate-900 pb-24">
      <div className="max-w-7xl mx-auto px-4 py-4">
        <h1 className="text-xl font-bold text-white mb-1">🏖️ Cuti Saya</h1>
        <p className="text-xs text-slate-400 mb-4">Kuota cuti & riwayat pengajuan</p>

        {/* Quota Card */}
        <GlassCard className="p-4 mb-4">
          <div className="flex items-center justify-between mb-3">
            <span className="text-sm text-slate-300">Kuota Tahunan</span>
            <span className="text-sm font-bold text-white">{used}/{quota} hari</span>
          </div>
          <div className="w-full bg-slate-700 rounded-full h-2.5 mb-2">
            <div className="h-2.5 rounded-full bg-emerald-500 transition-all" style={{ width: Math.min(pct, 100) + "%" }} />
          </div>
          <div className="flex justify-between text-[11px] text-slate-500">
            <span>{pct}% terpakai</span>
            <span>{remaining} hari tersisa</span>
          </div>
        </GlassCard>

        {/* Leave History */}
        <h2 className="text-sm font-semibold text-white mb-2">Riwayat Pengajuan</h2>
        {requests.length === 0 ? (
          <EmptyState icon="🏖️" title="Belum ada pengajuan" subtitle="Ajukan cuti melalui menu Self-Service" />
        ) : (
          <div className="space-y-2">
            {requests.map((r, i) => (
              <GlassCard key={r.id || i} className="p-3">
                <div className="flex items-center justify-between mb-1">
                  <span className="text-sm text-white font-medium">{r.sub_type || r.type}</span>
                  <Badge variant={r.status === 'Approved' ? 'success' : r.status === 'Rejected' ? 'danger' : 'warning'}>
                    {r.status}
                  </Badge>
                </div>
                <p className="text-[11px] text-slate-400">{r.details_json || r.note || '-'}</p>
                <p className="text-[11px] text-slate-500 mt-1">{r.created_at ? new Date(r.created_at).toLocaleDateString('id-ID') : '-'}</p>
              </GlassCard>
            ))}
          </div>
        )}
      </div>
    </div>
  );
}
