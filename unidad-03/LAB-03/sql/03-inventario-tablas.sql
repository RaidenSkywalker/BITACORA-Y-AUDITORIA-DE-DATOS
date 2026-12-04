-- ============================================================
-- LAB-03 | Actividad 4: Catalogo minimo de datos (inventario tecnico)
-- Estudiante: Zamora Serrano Irvin Donovan
-- Fecha: 2026-12-04
-- Ejecutar desde LAB-03/:
--   Get-Content .\sql\03-inventario-tablas.sql | docker exec -i dba-u3-pg psql -U postgres -d comercial
-- ============================================================

ANALYZE;

\echo '--- Tablas del motor (relkind = r) ---'
SELECT n.nspname AS esquema,
       c.relname AS tabla,
       pg_get_userbyid(c.relowner) AS propietario_tecnico,
       c.reltuples::bigint AS filas_estimadas,
       pg_size_pretty(pg_total_relation_size(c.oid)) AS tamano,
       obj_description(c.oid, 'pg_class') AS descripcion
FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE c.relkind = 'r' AND n.nspname NOT IN ('pg_catalog', 'information_schema')
ORDER BY 1, 2;

\echo '--- Extra: vistas (activos que la consulta anterior no lista, como dba.bitacora) ---'
SELECT n.nspname AS esquema, c.relname AS vista, pg_get_userbyid(c.relowner) AS propietario_tecnico
FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE c.relkind = 'v' AND n.nspname NOT IN ('pg_catalog', 'information_schema')
ORDER BY 1, 2;