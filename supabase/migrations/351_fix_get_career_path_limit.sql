-- 351_fix_get_career_path_limit.sql
-- P3-F14-BV sisa: get_career_path memakai LIMIT 3 pada ARRAY_AGG (di luar scope BV sebelumnya).
-- Pindahkan LIMIT ke subquery (pola migrasi 282) agar LIMIT benar-benar berlaku.
CREATE OR REPLACE FUNCTION public.get_career_path(p_nrp text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_emp RECORD;
  v_skills JSONB;
  v_next_level INT;
  v_recommendations TEXT[];
  v_nrp text := authz_current_nrp();
  v_is_admin boolean := authz_check_admin('employee.view_all');
  v_eff text := CASE WHEN v_is_admin THEN p_nrp ELSE v_nrp END;
BEGIN
  -- Get employee data (scoped: non-admin hanya boleh baca dirinya sendiri)
  SELECT e.nrp, e.nama, e.posisi, e.divisi, e.business_unit,
         COALESCE(ur.role_level, 1) AS current_level
  INTO v_emp
  FROM employees_master e
  LEFT JOIN user_roles ur ON ur.nrp = e.nrp
  WHERE e.nrp = v_eff;

  IF NOT FOUND THEN
    RETURN jsonb_build_object('ok', false, 'msg', 'Employee not found');
  END IF;

  -- Get current skills
  SELECT COALESCE(jsonb_agg(
    jsonb_build_object('skill', skill_name, 'level', level, 'target_level', target_level)
  ), '[]'::jsonb)
  INTO v_skills
  FROM hr_skills
  WHERE nrp = v_eff;

  -- Determine next level (max 5)
  v_next_level := LEAST(v_emp.current_level + 1, 5);

  -- Generate recommendations based on skill gaps (LIMIT dipindah ke subquery)
  SELECT ARRAY_AGG('Pelatihan ' || skill_name || ' (level ' || target_level || ')')
  INTO v_recommendations
  FROM (
    SELECT skill_name, target_level
    FROM hr_skills
    WHERE nrp = v_eff AND level < target_level
    LIMIT 3
  ) sub;

  RETURN jsonb_build_object(
    'ok', true,
    'current_position', v_emp.posisi,
    'current_level', v_emp.current_level,
    'next_level', v_next_level,
    'division', v_emp.divisi,
    'business_unit', v_emp.business_unit,
    'skills', v_skills,
    'recommendations', COALESCE(v_recommendations, ARRAY[]::TEXT[]),
    'career_path', jsonb_build_array(
      jsonb_build_object('level', 1, 'title', 'Staff'),
      jsonb_build_object('level', 2, 'title', 'Senior Staff'),
      jsonb_build_object('level', 3, 'title', 'Supervisor'),
      jsonb_build_object('level', 4, 'title', 'Manager'),
      jsonb_build_object('level', 5, 'title', 'Director')
    )
  );
END;
$function$;
