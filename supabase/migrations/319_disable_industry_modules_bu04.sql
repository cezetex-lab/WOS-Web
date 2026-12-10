-- Restrict corporate (BU04) workers from industry modules (mining/mill/estate).
-- Only BU04 had business_unit_modules rows enabling all industry modules.
UPDATE business_unit_modules
SET is_enabled = FALSE,
    toggled_by = 'SYSTEM',
    toggled_at = now()
WHERE business_unit_id = 'BU04'
  AND module_code IN (
        SELECT module_code FROM module_definitions WHERE is_industry_module = TRUE
  );

-- Ensure no stray enabled industry rows remain for BU04.
-- (Rows that did not exist stay absent; get_enabled_modules treats missing industry row as disabled.)