/**
 * DynamicRoutes.tsx — Renders routes dynamically from module_definitions table.
 *
 * Reads route_path, route_component, route_group from DB.
 * Maps route_component → lazy React component via route-config.ts.
 * No hardcoded routes — add modules from Owner Dashboard → Module Management.
 */
import React, { Suspense, useState, useEffect, ComponentType } from 'react';
import { useLocation, Navigate } from 'react-router-dom';
import { rpc, getSession } from '@/lib/supabase-browser';
import { areaFromPath } from '@/lib/menu-builder';
import { getComponent } from '@/lib/route-config';
import LazyLoad from './LazyLoad';
import ErrorBoundary from './ErrorBoundary';

/** Wraps a page component with the app chrome (Layout/BottomNav/Drawer). */
export type WithNavFn = (Component: ComponentType<any>, props?: any) => React.ReactNode;

interface DynamicRoutesProps { withNav?: WithNavFn; }
function RouteWrapper({ Component, name }: { Component: ComponentType<any>; name?: string }) {
  // key by component name: remounts ErrorBoundary on route change so an
  // error caught on one page isn't shown on every later page.
  return (
    <ErrorBoundary key={name || 'Page'} fallbackName={name || 'Page'}>
      <LazyLoad>
        <Component />
      </LazyLoad>
    </ErrorBoundary>
  );
}

/**
 * Fetches ALL modules with route config from DB.
 * Admin routes should always be registered (access control is inside components).
 */
async function fetchAllRouteConfig(pArea?: string) {
  // NOTE: rpc() helper mengembalikan DATA MENTAH (array jsonb dari
  // get_enabled_modules), bukan envelope {data, error}. Jangan destructure.
  // ISOLASI: load modules HANYA untuk area saat ini (admin/worker/dashboard).
  // Admin TIDAK bisa akses worker routes, worker TIDAK bisa akses admin routes.
  const res = await rpc('get_enabled_modules', pArea ? { p_area: pArea } : {});
  const list = Array.isArray(res) ? res : (Array.isArray(res?.data) ? res.data : []);
  // empty list handled by caller (0 routes → loading state)

  return list
    .filter((m: any) => m.route_path && m.route_component)
    .map((m: any) => ({
      path: m.route_path,
      componentName: m.route_component,
      group: m.route_group || 'worker',
      code: m.module_code,
    }));
}

const normalizePath = (p: string) => ((p || '').replace(/\/+$/, '') || '/');

/**
 * Roles that may open /admin/* dynamic pages.
 * P2-F14-BL/BM (decision 2026-12-11): a worker must not see admin pages.
 * get_enabled_modules('admin') does not filter by role, so the check lives here:
 * one guard covers every /admin/* route from module_definitions.
 */
const ADMIN_AREA_ROLES = [
  'ceo', 'admin_pusat', 'admin_hrd', 'admin_finance', 'admin_operasional',
  'admin_mining', 'admin_mill', 'admin_estate', 'owner',
];

export default function DynamicRoutes({ withNav }: DynamicRoutesProps) {
  const [routes, setRoutes] = useState<any[]>([]);
  const [loading, setLoading] = useState(true);
  const location = useLocation();
  const area = areaFromPath(location.pathname);

  // Admin-area gate: owner bypasses; any other role must be an admin role.
  const session = getSession();
  const isOwner = session?.is_owner === true || session?.role === 'owner';
  const adminAreaBlocked =
    area === 'admin' && !isOwner && !ADMIN_AREA_ROLES.includes(session?.role ?? '');

  useEffect(() => {
    let cancelled = false;
    (async () => {
      const area = areaFromPath(location.pathname);
      const config = await fetchAllRouteConfig(area);
      if (!cancelled) {
        setRoutes(config);
        setLoading(false);
      }
    })();
    return () => { cancelled = true; };
  }, [location.pathname]);

  if (adminAreaBlocked) return <Navigate to="/" replace />;
  if (loading) return <div className="p-4 text-white">Loading routes...</div>;

  // NOTE: route_path values from module_definitions are absolute paths (e.g. /admin/payroll).
  // A nested <Routes> can never match here: this component renders inside <Route path="/*">,
  // so the splat already consumes the whole location — match the current path manually instead.
  const current = normalizePath(location.pathname);
  const match = routes.find(r => normalizePath(r.path) === current);

  if (!match) {
    // If routes array is empty, auth context is missing (no Supabase Auth session)
    // — don't bounce to / which causes a login loop. Show a minimal state instead.
    if (routes.length === 0) {
      return (
        <div className="min-h-screen flex items-center justify-center bg-gradient-to-br from-slate-900 via-purple-900 to-slate-900">
          <div className="text-center">
            <div className="animate-spin w-8 h-8 border-2 border-white border-t-transparent rounded-full mx-auto mb-4"></div>
            <p className="text-white text-sm">Memuat modul...</p>
            <p className="text-slate-400 text-xs mt-2">Jika pesan ini terus muncul, silakan login ulang.</p>
          </div>
        </div>
      );
    }
    return <Navigate to="/" replace />;
  }

  const Component = getComponent(match.componentName);
  if (!Component) {
    // Unknown component — redirect to login.
    return <Navigate to="/" replace />;
  }

  return (
    <Suspense fallback={<div className="flex items-center justify-center h-64 text-slate-400">Loading...</div>}>
      {withNav ? withNav(Component) : <Component />}
    </Suspense>
  );
}
