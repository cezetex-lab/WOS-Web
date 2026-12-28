// ============================================================
// AssetManagement.tsx — #131-134 Asset Management
// RPC: admin_get_assets, admin_get_asset_assignments, checkout_asset, checkin_asset
// ============================================================

import React, { useState, useEffect, useCallback } from 'react';
import { rpc, getSession, isRpcError } from '@/lib/supabase-browser';
import useAdminAuth from '@/hooks/useAdminAuth';
import {
  PageLayout, GlassCard, Button, Badge, LoadingSpinner,
  EmptyState, Tabs, StatItem
} from '@/lib/design-system';

// Inline Modal
interface ModalProps { onClose: () => void; title: string; children: React.ReactNode; }
function Modal({ onClose, title, children }: ModalProps) {
  useAdminAuth(["admin_pusat", "admin_operasional"]);
  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/60 p-4" onClick={onClose}>
      <div className="bg-slate-900 border border-slate-700 rounded-2xl w-full max-w-md max-h-[80vh] overflow-y-auto p-4" onClick={e => e.stopPropagation()}>
        <div className="flex items-center justify-between mb-3">
          <h3 className="text-white font-semibold text-sm">{title}</h3>
          <button onClick={onClose} className="text-slate-400 hover:text-white text-lg">✕</button>
        </div>
        {children}
      </div>
    </div>
  );
}

const CATEGORIES = [
  { key: 'all', label: '📦 Semua' },
  { key: 'equipment', label: '🚜 Alat Berat' },
  { key: 'vehicle', label: '🚛 Kendaraan' },
  { key: 'it', label: '💻 IT & Elektronik' },
  { key: 'office', label: '🏢 Kantor' },
  { key: 'safety', label: '🦺 Safety' },
];

const CONDITION_COLORS = { good: 'green', fair: 'yellow', poor: 'red', maintenance: 'orange' };

interface AssetRow {
  id?: string | number;
  asset_name?: string;
  category?: string;
  serial_number?: string;
  location?: string;
  status?: string;
  assigned_to?: string | null;
  assigned_name?: string | null;
  purchase_date?: string | null;
}

interface AssignmentRow {
  id?: string | number;
  asset_id?: string | number;
  asset_name?: string;
  nrp?: string | null;
  nama?: string | null;
  checkout_date?: string | null;
  checkin_date?: string | null;
  condition_out?: string | null;
  condition_in?: string | null;
}

export default function AssetManagement() {
  const nrp = getSession()?.nrp;
  const [loading, setLoading] = useState(true);
  const [assets, setAssets] = useState<AssetRow[]>([]);
  const [assignments, setAssignments] = useState<AssignmentRow[]>([]);
  const [error, setError] = useState<string | null>(null);
  const [tab, setTab] = useState('inventory');
  const [catFilter, setCatFilter] = useState('all');
  const [showCheckout, setShowCheckout] = useState<AssetRow | null>(null);
  const [showCheckin, setShowCheckin] = useState<AssetRow | null>(null);
  const [condition, setCondition] = useState('good');

  const fetchAssets = useCallback(async () => {
    setLoading(true);
    setError(null);
    try {
      const [a1, a2] = await Promise.all([
        rpc<{ ok?: boolean; data?: AssetRow[]; msg?: string }>('admin_get_assets'),
        rpc<{ ok?: boolean; data?: AssignmentRow[]; msg?: string }>('admin_get_asset_assignments'),
      ]);
      const errors: string[] = [];
      if (isRpcError(a1) || !a1?.ok) {
        setAssets([]);
        errors.push((isRpcError(a1) ? a1.msg : a1?.msg) || 'Gagal memuat daftar aset.');
      } else {
        setAssets(Array.isArray(a1.data) ? a1.data : []);
      }
      if (isRpcError(a2) || !a2?.ok) {
        setAssignments([]);
        errors.push((isRpcError(a2) ? a2.msg : a2?.msg) || 'Gagal memuat data peminjaman aset.');
      } else {
        setAssignments(Array.isArray(a2.data) ? a2.data : []);
      }
      if (errors.length > 0) setError(errors.join(' · '));
    } catch (e) {
      setAssets([]);
      setAssignments([]);
      setError(e instanceof Error ? e.message : 'Gagal memuat data aset.');
    }
    setLoading(false);
  }, []);

  useEffect(() => { fetchAssets(); }, [fetchAssets]);

  const handleCheckout = async (assetId: string | number | undefined) => {
    if (assetId === undefined || assetId === null) { setError('ID aset tidak valid.'); return; }
    try {
      const res = await rpc<{ ok?: boolean; msg?: string }>('checkout_asset', { p_asset_id: assetId, p_nrp: nrp });
      if (isRpcError(res) || !res?.ok) {
        setError((isRpcError(res) ? res.msg : res?.msg) || 'Gagal checkout aset.');
        return;
      }
      setShowCheckout(null);
      fetchAssets();
    } catch (e) {
      setError(e instanceof Error ? e.message : 'Gagal checkout aset.');
    }
  };

  const handleCheckin = async (assetId: string | number | undefined) => {
    if (assetId === undefined || assetId === null) { setError('ID aset tidak valid.'); return; }
    try {
      const res = await rpc<{ ok?: boolean; msg?: string }>('checkin_asset', { p_asset_id: assetId, p_condition: condition });
      if (isRpcError(res) || !res?.ok) {
        setError((isRpcError(res) ? res.msg : res?.msg) || 'Gagal check-in aset.');
        return;
      }
      setShowCheckin(null);
      setCondition('good');
      fetchAssets();
    } catch (e) {
      setError(e instanceof Error ? e.message : 'Gagal check-in aset.');
    }
  };

  const assetsOf = (category: string) => assets.filter(a => String(a.category || '').toLowerCase() === category);
  const filtered = catFilter === 'all' ? assets : assetsOf(catFilter);
  const totalAssets = assets.length;
  const checkedOut = assignments.filter(a => !a.checkin_date).length;
  const available = totalAssets - checkedOut;

  const tabs = [
    { id: 'inventory', label: '📦 Inventaris' },
    { id: 'assignments', label: '🔄 Check-in/out' },
    { id: 'vehicles', label: '🚛 Kendaraan' },
    { id: 'facility', label: '🏢 Fasilitas' },
  ];

  return (
    <PageLayout title="📦 Manajemen Aset">
      <div className="space-y-4">
        <Tabs tabs={tabs} active={tab} onChange={setTab} />

        {error && (
          <GlassCard className="p-3 border border-red-500/30">
            <p className="text-xs text-red-300 mb-2">{error}</p>
            <button onClick={fetchAssets} className="px-3 py-1.5 rounded-lg text-xs font-semibold bg-red-500/20 text-red-300 hover:bg-red-500/30">
              Muat ulang
            </button>
          </GlassCard>
        )}

        {/* Stats */}
        <div className="grid grid-cols-3 gap-3">
          <StatItem label="Total Aset" value={totalAssets} />
          <StatItem label="Tersedia" value={available} color="green" />
          <StatItem label="Dipinjam" value={checkedOut} color="orange" />
        </div>

        {tab === 'inventory' && (
          <>
            {/* Category Filter */}
            <div className="flex gap-2 overflow-x-auto pb-2">
              {CATEGORIES.map(c => (
                <button
                  key={c.key}
                  onClick={() => setCatFilter(c.key)}
                  className={`px-3 py-1.5 rounded-lg text-xs whitespace-nowrap transition-all ${
                    catFilter === c.key ? 'bg-blue-700 text-white' : 'bg-slate-800 text-slate-300 hover:bg-slate-700'
                  }`}
                >
                  {c.label}
                </button>
              ))}
            </div>

            {loading ? <LoadingSpinner /> : filtered.length === 0 ? (
              <EmptyState icon="📦" title={error ? 'Data aset tidak dapat dimuat' : 'Belum ada aset'} subtitle={error ? 'Coba muat ulang setelah koneksi stabil.' : 'Aset akan muncul di sini setelah didaftarkan'} />
            ) : (
              <div className="space-y-2">
                {filtered.map((a, i) => (
                  <GlassCard key={a.id ?? i} className="p-3">
                    <div className="flex items-center justify-between">
                      <div className="flex-1">
                        <p className="text-white text-sm font-medium">{a.asset_name || '-'}</p>
                        <p className="text-slate-400 text-xs">{a.category || '-'} · {a.location || '-'}</p>
                      </div>
                      <Badge status={a.status || '-'} type={CONDITION_COLORS[String(a.status || '').toLowerCase() as keyof typeof CONDITION_COLORS] || 'default'} />
                    </div>
                  </GlassCard>
                ))}
              </div>
            )}
          </>
        )}

        {tab === 'assignments' && (
          loading ? <LoadingSpinner /> : assignments.length === 0 ? (
            <EmptyState icon="🔄" title={error ? 'Data peminjaman tidak dapat dimuat' : 'Belum ada peminjaman'} subtitle={error ? 'Coba muat ulang setelah koneksi stabil.' : 'Check-in/out aset akan tercatat di sini'} />
          ) : (
            <div className="space-y-2">
              {assignments.map((a, i) => (
                <GlassCard key={a.id ?? i} className="p-3">
                  <div className="flex items-center justify-between">
                    <div>
                      <p className="text-white text-sm">{a.asset_name || `Aset #${a.asset_id ?? '-'}`}</p>
                      <p className="text-slate-400 text-xs">
                        oleh: {a.nrp || '-'}{a.nama ? ` (${a.nama})` : ''} · {a.checkout_date || '-'}
                      </p>
                    </div>
                    <Badge status={a.checkin_date ? '✅ Dikembalikan' : '🔄 Dipinjam'} type={a.checkin_date ? 'success' : 'warning'} />
                  </div>
                </GlassCard>
              ))}
            </div>
          )
        )}

        {tab === 'vehicles' && (
          loading ? <LoadingSpinner /> : (
            <div className="space-y-2">
              {assetsOf('vehicle').length === 0 ? (
                <EmptyState icon="🚛" title={error ? 'Data kendaraan tidak dapat dimuat' : 'Belum ada kendaraan'} subtitle={error ? 'Coba muat ulang setelah koneksi stabil.' : 'Data kendaraan akan muncul setelah didaftarkan'} />
              ) : (
                assetsOf('vehicle').map((a, i) => (
                  <GlassCard key={a.id ?? i} className="p-3">
                    <p className="text-white text-sm">{a.asset_name || '-'}</p>
                    <p className="text-slate-400 text-xs">{a.serial_number || '-'} · {a.status || '-'}</p>
                  </GlassCard>
                ))
              )}
            </div>
          )
        )}

        {tab === 'facility' && (
          <EmptyState icon="🏢" title="Fasilitas Kantor" subtitle="Pengajuan perbaikan mess, perumahan, atau fasilitas akan ada di sini" />
        )}
      </div>

      {/* Checkout Modal */}
      {showCheckout && (
        <Modal onClose={() => setShowCheckout(null)} title="📤 Checkout Aset">
          <div className="space-y-3">
            <p className="text-slate-300 text-sm">Pinjam aset: {showCheckout.asset_name || '-'}?</p>
            <Button onClick={() => handleCheckout(showCheckout.id)} className="w-full">✅ Konfirmasi Pinjam</Button>
          </div>
        </Modal>
      )}

      {/* Checkin Modal */}
      {showCheckin && (
        <Modal onClose={() => setShowCheckin(null)} title="📥 Check-in Aset">
          <div className="space-y-3">
            <p className="text-slate-300 text-sm">Kembalikan: {showCheckin.asset_name || '-'}</p>
            <div>
              <label className="text-xs text-slate-400 mb-1 block">Kondisi Saat Dikembalikan</label>
              <div className="flex gap-2">
                {['good', 'fair', 'poor'].map(c => (
                  <button
                    key={c}
                    onClick={() => setCondition(c)}
                    className={`flex-1 py-2 rounded-lg text-xs font-semibold ${
                      condition === c ? 'bg-blue-700 text-white' : 'bg-slate-700 text-slate-300'
                    }`}
                  >
                    {c === 'good' ? '✅ Baik' : c === 'fair' ? '⚠️ Cukup' : '🔴 Rusak'}
                  </button>
                ))}
              </div>
            </div>
            <Button onClick={() => handleCheckin(showCheckin.id)} className="w-full">✅ Kembalikan</Button>
          </div>
        </Modal>
      )}
    </PageLayout>
  );
}
