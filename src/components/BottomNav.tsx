interface BottomNavProps { onMenuClick?: () => void; }

// src/components/BottomNav.tsx
import React from 'react';
import { Link, useLocation } from 'react-router-dom';
import { getSession } from '@/lib/supabase-browser';
import { getUserModules } from '@/lib/business-units';

// BU-specific worker nav items
const WORKER_NAV = {
  MINING: [
    { to: '/worker', icon: '🏠', label: 'Beranda' },
    { to: '/worker/simper', icon: '⛏️', label: 'SIMPER' },
    { to: '/worker/tasks', icon: '📋', label: 'Tasks' },
    { to: '/worker/profile', icon: '👤', label: 'Saya' },
  ],
  ESTATE: [
    { to: '/worker', icon: '🏠', label: 'Beranda' },
    { to: '/worker/harvest', icon: '🌾', label: 'Panen' },
    { to: '/worker/tasks', icon: '📋', label: 'Tasks' },
    { to: '/worker/profile', icon: '👤', label: 'Saya' },
  ],
  MILL: [
    { to: '/worker', icon: '🏠', label: 'Beranda' },
    { to: '/worker/shift', icon: '🔄', label: 'Shift' },
    { to: '/worker/tasks', icon: '📋', label: 'Tasks' },
    { to: '/worker/profile', icon: '👤', label: 'Saya' },
  ],
  HQ: [
    { to: '/worker', icon: '🏠', label: 'Beranda' },
    { to: '/worker/activities', icon: '📋', label: 'Aktivitas' },
    { to: '/worker/payroll', icon: '💰', label: 'Gaji' },
    { to: '/worker/profile', icon: '👤', label: 'Saya' },
  ],
};

const ROLE_CONFIG = {
  // Admin Pusat: full access
  admin_pusat: {
    home: '/admin',
    items: [
      { to: '/admin', icon: '🏠', label: 'Beranda' },
      { to: '/admin/employees', icon: '👥', label: 'Karyawan' },
      { to: '/admin/requests', icon: '📝', label: 'Pengajuan' },
      { to: '/admin/payroll', icon: '💰', label: 'Payroll' },
    ],
  },
  // Admin HRD: people + talent
  admin_hrd: {
    home: '/admin',
    items: [
      { to: '/admin', icon: '🏠', label: 'Beranda' },
      { to: '/admin/employees', icon: '👥', label: 'Karyawan' },
      { to: '/admin/requests', icon: '📝', label: 'Pengajuan' },
      { to: '/admin/kpi', icon: '📊', label: 'KPI' },
    ],
  },
  // Admin Finance: payroll + budget
  admin_finance: {
    home: '/admin',
    items: [
      { to: '/admin', icon: '🏠', label: 'Beranda' },
      { to: '/admin/payroll', icon: '💰', label: 'Payroll' },
      { to: '/admin/budget', icon: '📊', label: 'Budget' },
      { to: '/admin/export', icon: '📤', label: 'Export' },
    ],
  },
  // Admin Produksi: operations + assets
  admin_operasional: {
    home: '/admin',
    items: [
      { to: '/admin', icon: '🏠', label: 'Beranda' },
      { to: '/admin/timesheet', icon: '⏱️', label: 'Timesheet' },
      { to: '/admin/requests', icon: '📝', label: 'Pengajuan' },
      { to: '/admin/assets', icon: '🛠️', label: 'Aset' },
    ],
  },
  // Owner: full access (same as admin_pusat)
  owner: {
    home: '/admin',
    items: [
      { to: '/admin', icon: '🏠', label: 'Beranda' },
      { to: '/admin/employees', icon: '👥', label: 'Karyawan' },
      { to: '/admin/requests', icon: '📝', label: 'Pengajuan' },
      { to: '/admin/modules', icon: '🧩', label: 'Modules' },
    ],
  },
  // Industry Admins — STRICT area isolation: admin area routes only.
  admin_mining: {
    home: '/admin/mining',
    items: [
      { to: '/admin/mining', icon: '⛏️', label: 'Dashboard' },
      { to: '/admin/mining/simper', icon: '📋', label: 'SIMPER' },
      { to: '/admin/mining/safety', icon: '🦺', label: 'Safety' },
      { to: '/admin/mining/production', icon: '📊', label: 'Produksi' },
    ],
  },
  admin_mill: {
    home: '/admin/mill',
    items: [
      { to: '/admin/mill', icon: '🏭', label: 'Dashboard' },
      { to: '/admin/mill/boiler', icon: '🔥', label: 'Boiler' },
      { to: '/admin/mill/qc', icon: '🔬', label: 'QC Lab' },
      { to: '/admin/mill/maintenance', icon: '🔧', label: 'Maintenance' },
    ],
  },
  admin_estate: {
    home: '/admin/estate',
    items: [
      { to: '/admin/estate', icon: '🌴', label: 'Dashboard' },
      { to: '/admin/estate/harvest', icon: '🌾', label: 'Panen' },
      { to: '/admin/estate/blocks', icon: '🗺️', label: 'Block' },
      { to: '/admin/estate/transport', icon: '🚛', label: 'Transport' },
    ],
  },
  // Backward compat
  admin: {
    home: '/admin',
    items: [
      { to: '/admin', icon: '🏠', label: 'Beranda' },
      { to: '/admin/employees', icon: '👥', label: 'Karyawan' },
      { to: '/admin/requests', icon: '📝', label: 'Pengajuan' },
      { to: '/admin/payroll', icon: '💰', label: 'Payroll' },
    ],
  },
  manager: {
    home: '/dashboard',
    items: [
      { to: '/dashboard', icon: '🏠', label: 'Beranda' },
      { to: '/dashboard', icon: '👥', label: 'Tim' },
      { to: '/dashboard', icon: '📊', label: 'KPI' },
      { to: '/dashboard', icon: '📈', label: 'Analytics' },
    ],
  },
};

export function BottomNav({ onMenuClick }: BottomNavProps) {
  const location = useLocation();
  const session = getSession();
  // P1-F14-J: nav CEO memakai konfigurasi admin_pusat.
  const role = session?.role === 'ceo' ? 'admin_pusat' : (session?.role || 'worker');
  const path = location.pathname;
  // Nav mengikuti AREA tempat user berada (bukan role) — admin di /worker = nav worker
  const config = path.startsWith('/admin')
    ? (ROLE_CONFIG[role as keyof typeof ROLE_CONFIG] || ROLE_CONFIG.admin)
    : path.startsWith('/dashboard')
      ? ROLE_CONFIG.manager
      : { home: '/worker', items: WORKER_NAV[(session?.business_unit as keyof typeof WORKER_NAV) || 'HQ'] || WORKER_NAV.HQ };
  const isActive = (path: string) => location.pathname === path;

  return (
    <nav aria-label="Navigasi utama" className="fixed bottom-0 left-0 right-0 z-50 bg-slate-900/90 backdrop-blur-xl border-t border-white/10 px-2 pb-safe">
      <div className="max-w-7xl mx-auto flex items-center justify-around h-16">
        {config.items.map((item) => (
          <NavItem key={item.to} to={item.to} icon={item.icon} label={item.label} active={isActive(item.to)} />
        ))}
        <button onClick={onMenuClick} aria-label="Buka menu navigasi" className="flex flex-col items-center justify-center w-14 h-14 rounded-2xl text-slate-400 hover:text-white transition-all active:scale-95 focus:outline-none focus:ring-2 focus:ring-teal-400/50">
          <span className="text-2xl" aria-hidden="true">📌</span>
          <span className="text-micro font-medium">Menu</span>
        </button>
      </div>
    </nav>
  );
}

interface NavItemProps {
  to: string;
  icon: string;
  label: string;
  active: boolean;
}

function NavItem({ to, icon, label, active }: NavItemProps) {
  return (
    <Link to={to} aria-label={label} aria-current={active ? 'page' : undefined} className={`flex flex-col items-center justify-center w-14 h-14 rounded-2xl transition-all focus:outline-none focus:ring-2 focus:ring-teal-400/50 ${active ? 'text-teal-400 bg-teal-400/10' : 'text-slate-400 hover:text-white'}`}>
      <span className="text-2xl" aria-hidden="true">{icon}</span>
      <span className="text-micro font-medium">{label}</span>
    </Link>
  );
}
