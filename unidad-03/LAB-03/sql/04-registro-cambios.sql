-- ============================================================
-- LAB-03 | Actividad 7: Registro de cambios y conciliacion
-- Estudiante: Zamora Serrano Irvin Donovan
-- Fecha: 2026-12-04
-- Ejecutar UNA vez desde LAB-03/:
--   Get-Content .\sql\04-registro-cambios.sql | docker exec -i dba-u3-pg psql -U postgres -d comercial
-- Sin acentos a proposito: PowerShell los altera al enviar el archivo.
-- ============================================================

\echo '--- 1. Esquema y tabla del registro de cambios ---'
CREATE SCHEMA IF NOT EXISTS gobierno;
REVOKE ALL ON SCHEMA gobierno FROM PUBLIC;
CREATE TABLE IF NOT EXISTS gobierno.solicitudes_cambio (
  folio TEXT PRIMARY KEY,
  descripcion TEXT NOT NULL,
  solicitado_por TEXT NOT NULL,
  aprobado_por TEXT,
  ambiente TEXT NOT NULL CHECK (ambiente IN ('desarrollo', 'pruebas', 'produccion')),
  fecha_aprobacion TIMESTAMPTZ,
  ventana_inicio TIMESTAMPTZ,
  ventana_fin TIMESTAMPTZ
);
COMMENT ON TABLE gobierno.solicitudes_cambio IS 'Registro de solicitudes de cambio en la base comercial. Propietario: Comite de cambios. Custodio: DBA. Evidencia de POL-06.';

\echo '--- 2. Solicitud aprobada CAM-2026-014 ---'
INSERT INTO gobierno.solicitudes_cambio
  (folio, descripcion, solicitado_por, aprobado_por, ambiente, fecha_aprobacion, ventana_inicio, ventana_fin)
VALUES ('CAM-2026-014', 'Agregar columna canal_alta a clientes', 'Gerencia Comercial',
        'Comite de cambios', 'produccion', now() - interval '1 day',
        now() - interval '5 minutes', now() + interval '1 hour')
ON CONFLICT (folio) DO NOTHING;

\echo '--- 3. Cambio ejecutado dentro de su ventana ---'
ALTER TABLE clientes ADD COLUMN IF NOT EXISTS canal_alta VARCHAR(20);
COMMENT ON COLUMN clientes.canal_alta IS 'Canal por el que se registro el cliente. Cambio CAM-2026-014.';

\echo '--- 4. Verificacion de la ventana ---'
SELECT folio, aprobado_por,
       ventana_inicio <= now() AND now() <= ventana_fin AS dentro_de_ventana
FROM gobierno.solicitudes_cambio;

\echo '--- 5. Cambios de estructura y privilegios en TODOS los archivos de bitacora ---'
SELECT f.name AS archivo, l.num AS linea,
       substr(l.linea, 1, 23) AS momento,
       substring(l.linea from 'user=([^ ]*)') AS usuario,
       regexp_replace(substring(l.linea from 'statement: (.*)$'), 'PASSWORD ''[^'']*''', 'PASSWORD ''<REDACTED>''', 'gi') AS sentencia
FROM pg_ls_logdir() f
CROSS JOIN LATERAL regexp_split_to_table(pg_read_file('log/' || f.name), E'\n') WITH ORDINALITY AS l(linea, num)
WHERE l.linea ~ 'statement: (CREATE|ALTER|DROP|GRANT|REVOKE)'
ORDER BY f.name, l.num;