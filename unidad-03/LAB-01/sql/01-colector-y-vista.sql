-- LAB-01 · Actividad 1 y 2 · Colector de bitácora y vista dba.bitacora
-- Servidor: dba-u3-pg (PostgreSQL 16.15). Sesión de administrador.

-- Actividad 1: configuración de registro por defecto
SELECT name, setting, source FROM pg_settings
WHERE name IN ('log_destination', 'logging_collector', 'log_directory', 'log_filename',
 'log_connections', 'log_disconnections', 'log_line_prefix',
 'log_statement', 'log_min_error_statement', 'log_timezone') ORDER BY name;

-- Actividad 2: activar el colector (requiere reinicio: docker restart dba-u3-pg)
ALTER SYSTEM SET logging_collector = on;
SELECT name, setting, pending_restart FROM pg_settings WHERE name = 'logging_collector';

-- Después del reinicio
SELECT name, setting, source FROM pg_settings WHERE name = 'logging_collector';
SELECT pg_current_logfile();

-- Vista de uso exclusivo del administrador
CREATE SCHEMA dba;
REVOKE ALL ON SCHEMA dba FROM PUBLIC;
CREATE VIEW dba.bitacora AS
SELECT t.n AS num, t.linea
FROM regexp_split_to_table(pg_read_file(pg_current_logfile()), E'\n')
  WITH ORDINALITY AS t(linea, n)
WHERE t.linea <> '';

SELECT num, linea FROM dba.bitacora ORDER BY num DESC LIMIT 10;
SELECT linea FROM dba.bitacora WHERE linea ILIKE '%update%';
SELECT linea FROM dba.bitacora WHERE linea ~ '(FATAL|ERROR)';
SELECT * FROM pg_ls_logdir();
