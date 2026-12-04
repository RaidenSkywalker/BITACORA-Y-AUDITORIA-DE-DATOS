-- ============================================================
-- LAB-03 | Actividad 3: Diccionario de datos operativo (COMMENT)
-- Estudiante: Zamora Serrano Irvin Donovan
-- Fecha: 2026-12-03
-- Ejecutar desde LAB-03/:
--   Get-Content .\sql\02-comentarios-diccionario.sql | docker exec -i dba-u3-pg psql -U postgres -d comercial
-- Sin acentos a proposito: PowerShell los altera al enviar el archivo.
-- ============================================================

COMMENT ON TABLE clientes IS 'Clientes de Comercializadora Norte. Propietario: Gerencia Comercial. Custodio: DBA. Clasificacion: confidencial (contiene datos personales).';
COMMENT ON COLUMN clientes.id IS 'Identificador interno del cliente. Generado por el sistema.';
COMMENT ON COLUMN clientes.nombre IS 'Nombre completo. Dato personal identificador directo.';
COMMENT ON COLUMN clientes.correo IS 'Correo de contacto. Dato personal. Uso: notificaciones al cliente.';
COMMENT ON COLUMN clientes.rfc IS 'RFC del cliente. Dato personal. Uso: facturacion. Cambios auditados en auditoria.cambios_clientes.';
COMMENT ON COLUMN clientes.edad IS 'Edad en anos cumplidos. Dato personal. Uso: analitica agregada.';
COMMENT ON COLUMN clientes.telefono IS 'Telefono de contacto. Dato personal. Uso: contacto con el cliente y soporte.';
COMMENT ON COLUMN clientes.ciudad IS 'Ciudad de residencia. Dato personal (cuasi-identificador al combinarse con otros). Uso: analitica agregada y logistica.';
COMMENT ON COLUMN clientes.codigo_postal IS 'Codigo postal. Dato personal (cuasi-identificador al combinarse con otros). Uso: analitica agregada y envios.';
COMMENT ON COLUMN clientes.fecha_alta IS 'Fecha y hora de alta del cliente. Generada por el sistema. Uso: calculo del periodo de retencion.';
COMMENT ON COLUMN clientes.segmento IS 'Segmento comercial del cliente. Columna agregada en el LAB-01. Uso: analitica comercial.';

\echo '--- Diccionario: estructura + significado ---'
SELECT c.ordinal_position AS pos,
       c.column_name AS columna,
       c.data_type AS tipo,
       c.character_maximum_length AS longitud,
       c.is_nullable AS acepta_nulos,
       c.column_default AS valor_por_defecto,
       col_description('public.clientes'::regclass, c.ordinal_position) AS descripcion
FROM information_schema.columns c
WHERE c.table_schema = 'public' AND c.table_name = 'clientes'
ORDER BY c.ordinal_position;

\echo '--- Pregunta 2: ¿quedaron los COMMENT en la bitacora? ---'
SELECT num, substr(linea, 1, 23) AS momento,
       substring(linea from 'user=([^ ]*)') AS usuario,
       left(substring(linea from 'statement: (.*)$'), 60) AS sentencia
FROM dba.bitacora WHERE linea ~ 'statement: COMMENT' ORDER BY num;