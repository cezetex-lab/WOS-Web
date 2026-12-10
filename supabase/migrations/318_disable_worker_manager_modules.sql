-- 318_disable_worker_manager_modules.sql
-- Worker module should expose only personal self-service pages.
-- Manager/supervisor/division-level pages (okr, compensation, continuous-perf,
-- perf-trend, performance-notes, task-board) belong to the Dashboard module,
-- not the Worker module. Deactivate them so they stop leaking into worker menu.

UPDATE module_definitions
SET is_active = FALSE
WHERE module_code IN (
  'worker_compensation',
  'worker_continuous',
  'worker_okr',
  'worker_perf_trend',
  'worker_perf_notes',
  'worker_taskboard'
);
