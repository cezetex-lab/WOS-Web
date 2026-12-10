-- 344: P2-F14-AR (partial) — populate employees_master.level_jabatan from user_roles.role_level.
-- hr_org remains empty (no hierarchy source); TEAM scope stays unused; DEPARTMENT/BU scopes work.
UPDATE employees_master em
SET level_jabatan = ur.role_level
FROM user_roles ur
WHERE ur.nrp = em.nrp
  AND (em.level_jabatan IS NULL);
