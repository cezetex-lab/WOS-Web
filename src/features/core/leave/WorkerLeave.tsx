// WorkerLeave.tsx — Worker Leave Page
import { getSession } from '@/lib/supabase-browser';
import { useRpcQuery } from '@/hooks/useRpcQuery';
import { GlassCard, Badge, LoadingSpinner, EmptyState } from '@/lib/design-system';

function toNumber(v: unknown): number | null {
  if (v === null || v === undefined || v === '') return null;
  const n = Number(v);
  return Number.isFinite(n) ? n : null;
}

export default function WorkerLeave() {
  const nrp = getSession()?.nrp;

  const { data: leaveData, isLoading: l1, error: leaveError, refetch: refetchLeave } = useRpcQuery<any>({
    fn: 'get_worker_leave',
    params: { p_nrp: nrp ?? '' },
    enabled: !!nrp,
    defaultValue: null,
  });

  const { data: requestsRaw, isLoading: l2, error: requestsError } = useRpcQuery<any>({
    fn: 'get_worker_requests',
    params: { p_nrp: nrp ?? '', p_type: 'CUTI' },
    enabled: !!nrp,
    defaultValue: null,
  });

  const loading = l1 || l2;

  if (loading) return <div className="min-h-screen bg-gradient-to-b from-slate-900 via-slate-800 to-slate-900 flex items-center justify-center"><LoadingSpinner text="Memuat data cuti..." /></div>;

  const leaveRow = Array.isArray(leaveData?.data)
    ? leaveData.data[0]
    : (Array.isArray(leaveData) ? leaveData[0] : (leaveData?.ok === false ? null : leaveData));
  const quota = toNumber(leaveRow?.kuota_cuti);
  const used = toNumber(leaveRow?.cuti_terpakai);
  const remaining = quota !== null && used !== null ? quota - used : null;
  const pct = quota !== null && used !== null && quota > 0 ? Math.round((used / quota) * 100) : null;
  const quotaError = leaveError?.msg || (leaveData?.ok === false ? leaveData?.msg : null);

  const requests = Array.isArray(requestsRaw?.data)
    ? requestsRaw.data
    : (Array.isArray(requestsRaw) ? requestsRaw : []);
  const requestError = requestsError?.msg || (requestsRaw?.ok === false ? requestsRaw?.msg : null);

  return (
    <div className="min-h-screen bg-gradient-to-b from-slate-900 via-slate-800 to-slate-900 pb-24">
      <div className="max-w-7xl mx-auto px-4 py-4">
        <h1 className="text-xl font-bold text-white mb-1">🏖️ Cuti Saya</h1>
        <p className="text-xs text-slate-400 mb-4">Kuota cuti & riwayat pengajuan</p>

        {quotaError && (
          <GlassCard className="p-3 mb-4 border border-red-500/30">
            <p className="text-xs text-red-300 mb-2">{quotaError}</p>
            <button onClick={refetchLeave} className="px-3 py-1.5 rounded-lg text-xs font-semibold bg-red-500/20 text-red-300 hover:bg-red-500/30">
              Muat ulang
            </button>
          </GlassCard>
        )}

        {/* Quota Card */}
        {quota === null || used === null ? (
          <GlassCard className="p-4 mb-4">
            <EmptyState
              icon="🏖️"
              title="Kuota cuti belum tersedia"
              subtitle={quotaError ? 'Coba muat ulang setelah koneksi stabil.' : 'Data kuota cuti belum dikirim server.'}
            />
          </GlassCard>
        ) : (
          <GlassCard className="p-4 mb-4">
            <div className="flex items-center justify-between mb-3">
              <span className="text-sm text-slate-300">Kuota Tahunan</span>
              <span className="text-sm font-bold text-white">{used}/{quota} hari</span>
            </div>
            <div className="w-full bg-slate-700 rounded-full h-2.5 mb-2">
              <div className="h-2.5 rounded-full bg-emerald-500 transition-all" style={{ width: `${pct === null ? 0 : Math.min(pct, 100)}%` }} />
            </div>
            <div className="flex justify-between text-[11px] text-slate-500">
              <span>{pct === null ? '-' : `${pct}% terpakai`}</span>
              <span>{remaining === null ? '-' : `${remaining} hari tersisa`}</span>
            </div>
          </GlassCard>
        )}

        {/* Leave History */}
        <h2 className="text-sm font-semibold text-white mb-2">Riwayat Pengajuan</h2>
        {requestError && (
          <GlassCard className="p-3 mb-3 border border-red-500/30">
            <p className="text-xs text-red-300">{requestError}</p>
          </GlassCard>
        )}
        {requests.length === 0 ? (
          <EmptyState
            icon="🏖️"
            title={requestError ? 'Riwayat pengajuan tidak dapat dimuat' : 'Belum ada pengajuan'}
            subtitle={requestError ? 'Coba muat ulang setelah koneksi stabil.' : 'Ajukan cuti melalui menu Self-Service'}
          />
        ) : (
          <div className="space-y-2">
            {requests.map((r: any, i: number) => (
              <GlassCard key={r.id || i} className="p-3">
                <div className="flex items-center justify-between mb-1">
                  <span className="text-sm text-white font-medium">{r.sub_type || r.type || '-'}</span>
                  <Badge variant={r.status === 'Approved' ? 'success' : r.status === 'Rejected' ? 'danger' : 'warning'}>
                    {r.status || '-'}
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
