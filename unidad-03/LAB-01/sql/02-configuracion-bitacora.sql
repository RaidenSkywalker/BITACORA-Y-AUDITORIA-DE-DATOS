-- LAB-01 · Actividades 4 y 7 · Configuración de la bitácora
-- Servidor: dba-u3-pg. Sesión de administrador.

-- Actividad 4
ALTER SYSTEM SET log_connections = on;
ALTER SYSTEM SET log_disconnections = on;
ALTER SYSTEM SET log_line_prefix = '%m [%p] user=%u db=%d app=%a client=%h ';
ALTER SYSTEM SET log_statement = 'ddl';
SELECT pg_reload_conf();
-- (esperar unos segundos y reconectar la sesión antes de verificar)

SELECT name, setting, source, sourcefile
FROM pg_settings
WHERE name IN ('log_connections', 'log_disconnections', 'log_line_prefix', 'log_statement');

SELECT num, linea FROM dba.bitacora ORDER BY num DESC LIMIT 12;

-- Actividad 7: subir el nivel a mod
ALTER SYSTEM SET log_statement = 'mod';
SELECT pg_reload_conf();
SELECT name, setting, source FROM pg_settings WHERE name = 'log_statement';

-- Consulta usada en la Actividad 5 para contar intentos fallidos por usuario
SELECT substring(linea from 'user=([^ ]+)') AS usuario, count(*) AS intentos_fallidos
FROM dba.bitacora
WHERE linea LIKE '%FATAL:%password authentication failed%'
GROUP BY 1
ORDER BY 2 DESC;
