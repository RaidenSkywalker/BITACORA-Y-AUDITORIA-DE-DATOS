-- ============================================================
-- LAB-03 | Actividad 1: Calidad de datos desde la operacion
-- Estudiante: Zamora Serrano Irvin Donovan
-- Ejecutar desde LAB-03/:
--   Get-Content .\sql\01-verificaciones-calidad.sql | docker exec -i dba-u3-pg psql -U postgres -d comercial
-- Sin acentos a proposito: PowerShell los altera al enviar el archivo a psql.
-- ============================================================

\echo '--- Simulacion: dos registros con errores (no se duplican si se repite) ---'
INSERT INTO clientes (nombre, correo, telefono, rfc, edad, ciudad, codigo_postal)
SELECT 'Ana Lopez', 'ANA.LOPEZ@example.test', '6671234567', 'LOAA850315AB', 41, 'Culiacan', '80000'
WHERE NOT EXISTS (SELECT 1 FROM clientes WHERE rfc = 'LOAA850315AB');

INSERT INTO clientes (nombre, correo, telefono, rfc, edad, ciudad, codigo_postal)
SELECT 'Jorge Diaz', 'sin-correo', '667', NULL, -3, 'Culiacan', '8000'
WHERE NOT EXISTS (SELECT 1 FROM clientes WHERE nombre = 'Jorge Diaz');

\echo '--- C1: posibles duplicados por correo ---'
SELECT lower(correo) AS correo_normalizado, count(*) AS registros, string_agg(id::text, ', ') AS ids
FROM clientes GROUP BY lower(correo) HAVING count(*) > 1;

\echo '--- C2: RFC con formato no valido o ausente ---'
SELECT id, nombre, rfc FROM clientes
WHERE rfc IS NULL OR rfc !~ '^[A-Z\u00D1&]{3,4}[0-9]{6}[A-Z0-9]{3}$';

\echo '--- C3: correo con formato no valido ---'
SELECT id, nombre, correo FROM clientes WHERE correo !~ '^[^@\s]+@[^@\s]+\.[^@\s]+$';

\echo '--- C4: edad fuera de rango ---'
SELECT id, nombre, edad FROM clientes WHERE edad IS NOT NULL AND (edad < 18 OR edad > 120);

\echo '--- Completitud ---'
SELECT count(*) AS total,
       count(*) FILTER (WHERE telefono IS NULL) AS sin_telefono,
       count(*) FILTER (WHERE rfc IS NULL) AS sin_rfc
FROM clientes;

\echo '--- Extra: telefono y codigo postal con longitud incorrecta ---'
SELECT id, nombre, telefono, codigo_postal FROM clientes
WHERE telefono !~ '^[0-9]{10}$' OR codigo_postal !~ '^[0-9]{5}$';