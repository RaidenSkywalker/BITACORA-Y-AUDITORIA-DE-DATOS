# Evidencia 06: Registro de cambios y conciliación

**Estudiante:** Zamora Serrano Irvin Donovan (grupo 4-3)<br>
**Actividad:** 7, Registro de cambios y conciliación<br>
**Script:** `sql/04-registro-cambios.sql`

## Registro de cambios creado
```sql
CREATE SCHEMA gobierno;  REVOKE ALL ON SCHEMA gobierno FROM PUBLIC;
CREATE TABLE gobierno.solicitudes_cambio ( folio TEXT PRIMARY KEY, descripcion TEXT NOT NULL, solicitado_por TEXT NOT NULL,
  aprobado_por TEXT, ambiente TEXT NOT NULL CHECK (ambiente IN ('desarrollo','pruebas','produccion')),
  fecha_aprobacion TIMESTAMPTZ, ventana_inicio TIMESTAMPTZ, ventana_fin TIMESTAMPTZ );
```
Solicitud aprobada y cambio ejecutado dentro de su ventana:
```sql
INSERT INTO gobierno.solicitudes_cambio (...) VALUES ('CAM-2026-014', 'Agregar columna canal_alta a clientes',
  'Gerencia Comercial', 'Comité de cambios', 'produccion', now() - interval '1 day', now() - interval '5 minutes', now() + interval '1 hour');
ALTER TABLE clientes ADD COLUMN canal_alta VARCHAR(20);
```
Verificación de la ventana:
```
    folio     |   aprobado_por    | dentro_de_ventana
--------------+-------------------+-------------------
 CAM-2026-014 | Comite de cambios | t
```
El `INSERT` se ejecutó a las 2026-12-04 07:49:25 UTC (`E5-...070147.log`, línea 46), de modo que la ventana va de aproximadamente 07:44 a 08:49 UTC; el `ALTER TABLE` ocurrió a las 07:50:12 UTC (línea 52), **dentro de la ventana**.

Capturas: [Schema_tabla](../img/Actividad7/Schema_tabla.png), [insert_gobiernoT](../img/Actividad7/insert_gobiernoT.png), [Cambio](../img/Actividad7/Cambio.png), [verificacion_ventana](../img/Actividad7/verificacion_ventana.png), [consulta_bitacora1-1](../img/Actividad7/consulta_bitacora1-1.png), [consulta_bitacora1-2](../img/Actividad7/consulta_bitacora1-2.png), [consulta_bitacora1-3](../img/Actividad7/consulta_bitacora1-3.png), [03-diccionario](../img/Actividad7/03-diccionario.png).

## Cómo se extrajeron los cambios
`dba.bitacora` solo lee el archivo vigente, y el servidor rotó su bitácora (5 archivos). Por eso el script lee **todos** los archivos con `pg_ls_logdir()` y `pg_read_file('log/' || nombre)`, y sustituye cualquier contraseña por `<REDACTED>`. Las líneas citadas son de los archivos exportados en `evidencias/E5-*.log`: **`051038`** = `E5-bitacora-postgresql-2026-11-29_051038.log` (LAB-01) y **`070147`** = `E5-bitacora-postgresql-2026-12-04_070147.log` (LAB-03).

## Tabla de conciliación (cambios de estructura y privilegios)
| # | Momento (UTC) | Usuario | Sentencia | Fuente | Folio | ¿Autorizado? | Hallazgo / clasificación |
|---|---|---|---|---|---|---|---|
| 1 | 2026-11-29 06:26:01 | postgres | `REVOKE UPDATE ON clientes FROM soporte_ana` | 051038 L31 | — | No | Preparación del LAB-01 (Act. 6); no había registro de cambios |
| 2 | 06:26:10 | postgres | `GRANT UPDATE ON clientes TO app_ventas` | 051038 L32 | — | No | Cambio de privilegios sin solicitud (H-03). Preparación del LAB-01 |
| 3 | 06:26:20 | postgres | `ALTER TABLE clientes ADD COLUMN segmento VARCHAR(20)` | 051038 L33 | — | No | Preparación del LAB-01 |
| 4 | 06:27:28 | postgres | `CREATE ROLE rol_temporal LOGIN PASSWORD '<REDACTED>'` | 051038 L34 | — | No | **Hallazgo H-04:** contraseña en texto claro en la bitácora original |
| 5 | 06:27:38 | postgres | `DROP ROLE rol_temporal` | 051038 L35 | — | No | Preparación del LAB-01 (cierra el experimento de la fila 4) |
| 6 | 06:35:43 | postgres | `ALTER SYSTEM SET log_statement = 'mod'` | 051038 L44 | — | No | Cambio de configuración del mecanismo de auditoría sin folio (H-03) |
| 7 | 06:56:32 | postgres | `DROP ROLE soporte_ana` | 051038 L61 | — | No | Intento **fallido** (L62: el rol tiene privilegios); sin efecto |
| 8 | 07:19:33 | postgres | `CREATE SCHEMA auditoria` | 051038 L80 | — | No | Preparación del LAB-01 (Parte B) |
| 9 | 07:19:52 | postgres | `REVOKE ALL ON SCHEMA auditoria FROM PUBLIC` | 051038 L81 | — | No | Preparación del LAB-01 (Parte B) |
| 10 | 07:21:03 | postgres | `CREATE TABLE auditoria.cambios_clientes (...)` | 051038 L82 | — | No | Preparación del LAB-01 (Parte B) |
| 11 | 07:32:04 | postgres | `CREATE OR REPLACE FUNCTION auditoria.registrar_cambio_cliente()` | 051038 L96 | — | No | Preparación del LAB-01 (Parte B) |
| 12 | 07:33:13 | postgres | `REVOKE ALL ON FUNCTION auditoria.registrar_cambio_cliente() FROM PUBLIC` | 051038 L119 | — | No | Preparación del LAB-01 (Parte B) |
| 13 | 07:33:29 | postgres | `CREATE TRIGGER trg_auditoria_clientes ...` | 051038 L120 | — | No | Preparación del LAB-01 (Parte B) |
| 14 | 08:11:16 | **app_ventas** | `ALTER TABLE clientes DISABLE TRIGGER trg_auditoria_clientes` | 051038 L149 | — | **No** | **Intento no autorizado, bloqueado** (L150: `must be owner of table clientes`). Hallazgo H-02 (intento) |
| 15 | 08:14:07 | postgres | `ALTER TABLE clientes DISABLE TRIGGER trg_auditoria_clientes` | 051038 L153 | — | **No** | **Hallazgo H-02 (Alta):** se desactivó el mecanismo de auditoría |
| 16 | 08:14:07 | postgres | `ALTER TABLE clientes ENABLE TRIGGER trg_auditoria_clientes` | 051038 L155 | — | **No** | Reactivación. Entre las filas 15 y 16 el `UPDATE` de la línea 154 cambió el RFC **sin quedar en la auditoría de datos** |
| 17 | 09:13:16 | postgres | `CREATE EXTENSION pgaudit` | 051038 L177 | — | No | Intento **fallido** (L178: la extensión no está instalada en este servidor); sin efecto |
| 18 | 2026-12-04 07:46:14 | postgres | `CREATE SCHEMA IF NOT EXISTS gobierno` | 070147 L33 | — | No | Preparación del LAB-03 (crea el propio registro de cambios; no puede tener folio antes de existir) |
| 19 | 07:46:32 | postgres | `REVOKE ALL ON SCHEMA gobierno FROM PUBLIC` | 070147 L34 | — | No | Preparación del LAB-03 |
| 20 | 07:46:42 | postgres | `CREATE TABLE IF NOT EXISTS gobierno.solicitudes_cambio (...)` | 070147 L35 | — | No | Preparación del LAB-03 |
| 21 | 07:50:12 | postgres | `ALTER TABLE clientes ADD COLUMN IF NOT EXISTS canal_alta VARCHAR(20)` | 070147 L52 | **CAM-2026-014** | **Sí** | Sin hallazgo; dentro de la ventana (`dentro_de_ventana = t`) |

**Resumen:** 21 sentencias; **1** con folio y autorizada; **20** sin folio: 13 de preparación de los laboratorios (filas 1, 2, 3, 5, 8 a 13 y 18 a 20), 2 intentos fallidos sin efecto (filas 7 y 17), 1 intento bloqueado de un usuario de la aplicación (fila 14), y 4 hallazgos con efecto (filas 4, 6, 15 y 16).

**Huecos de evidencia declarados.** Los siguientes cambios no aparecen en la bitácora y no se estiman:
1. Antes de las 2026-11-29 05:40:23 UTC `log_statement` valía `none`: no hay registro de la creación de la tabla `clientes`, de los roles, de la vista `dba.bitacora` ni del `UPDATE` del RFC a `GAMA780912XXX` (LAB-01, Act. 3).
2. Entre las 05:40:23 y las 06:35:43 UTC el nivel fue `ddl`: las modificaciones de datos no se registraban (LAB-01, Act. 7).
3. El archivo `E5-...2026-11-30_012725.log` muestra un apagado no limpio (líneas 5 y 6: `database system was interrupted` y `not properly shut down`). No hay evidencia de eventos entre las 09:13:16 UTC del 29-nov (último evento del archivo `051038`) y ese arranque.
4. Las marcas de tiempo no son monótonas en dos archivos: en `012725` la línea 1 dice 2026-11-30 01:27:25 y la 13 dice 2026-11-29 20:56:01; en `070147` la línea 10 dice 07:06:47 y la 11 dice 05:58:06. El orden cronológico no puede garantizarse en esos tramos.

Los 13 `COMMENT` (Actividades 3 y 7) no están en esta tabla porque el patrón de la guía solo busca `CREATE|ALTER|DROP|GRANT|REVOKE`; son de documentación y no cambian estructura ni privilegios.

## Preguntas
1. **¿Qué cambios de la bitácora no tienen folio? Clasifícalos.** Todos menos el de la fila 21 (CAM-2026-014). **Preparación del laboratorio:** las filas 1, 2, 3, 5, 8 a 13 y 18 a 20. **Hallazgos:** la contraseña en texto claro (fila 4), el cambio de configuración del registro (fila 6) y la desactivación del disparador con la reactivación (filas 15 y 16); además, los intentos fallidos o bloqueados (filas 7, 14 y 17), de severidad baja. Todos carecen de folio porque el registro de cambios se creó apenas en esta actividad; en producción cada uno habría necesitado solicitud aprobada.

2. **La desactivación del disparador (LAB-01, Act. 14), ¿qué tan grave es? ¿Qué distingue la línea 149 de la 153?** **Alta**: quien la hizo apagó el control que da evidencia de los cambios de datos y realizó un cambio de RFC sin auditoría (L154); el único rastro fue la bitácora. La línea 149 es de `app_ventas` y **falló** (`must be owner of table clientes`): no tuvo efecto, aunque es un intento no autorizado que debe revisarse. La línea 153 es de `postgres` y **se ejecutó**, con efecto real. (En la guía son las líneas 163 y 169.)

3. **¿Qué limitación tiene esta conciliación si `log_statement` estuvo en `none` durante algún periodo?** Que los cambios de ese periodo son invisibles: la conciliación solo compara lo registrado con lo autorizado, y lo no registrado no puede conciliarse. Ocurrió antes de las 05:40 UTC del 29-nov (hueco 1) y se declara como hueco, no como "sin cambios".

4. **¿Quién debería realizar la conciliación?** No el DBA que hizo los cambios, sino otra persona o área independiente (Auditoría interna o Seguridad de la información, con el Comité de cambios), porque quien opera no debe revisar sus propias acciones. El DBA entrega la evidencia y responde por los hallazgos.