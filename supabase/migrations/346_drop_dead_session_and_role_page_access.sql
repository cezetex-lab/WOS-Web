-- 346: P3-F14-CB/CC — drop dead role_page_access + session_store + 4 dead session functions.
DROP TABLE IF EXISTS role_page_access CASCADE;
DROP TABLE IF EXISTS session_store CASCADE;
DROP FUNCTION IF EXISTS create_session(text, text, integer);
DROP FUNCTION IF EXISTS validate_session(text);
DROP FUNCTION IF EXISTS delete_session(text);
DROP FUNCTION IF EXISTS cleanup_expired_sessions();
