# Evidencia 07: Evidencias técnicas del expediente (E1 a E6)

**Estudiante:** Zamora Serrano Irvin Donovan (grupo 4-3)<br>
**Actividad:** 8, Evidencias técnicas del expediente<br>
**Servidor:** `dba-u3-pg` (PostgreSQL 16.15) y `dba-u3-mongo` (MongoDB 7.0.48)

| ID | Archivo | Qué demuestra | SHA-256 |
|---|---|---|---|
| E1 | `E1-configuracion-registro.txt` | Configuración de registro vigente: colector, conexiones, desconexiones, prefijo, `log_statement = mod` | `3b62e8983a99bee6954bfa5c91e3648fdf3f362d256020867c233912172693ba` |
| E2 | `E2-privilegios.txt` | Privilegios vigentes sobre tablas: `app_ventas` (SELECT, UPDATE) y `soporte_ana` (SELECT) | `6077d47aea0356ea219afe0f2267fe920421114e81ce658f054859e6246b8808` |
| E3 | `E3-disparadores.txt` | El mecanismo de auditoría de datos está habilitado: `trg_auditoria_clientes`, `tgenabled = O` | `50440894270faeca401c5cdc79dc4f611547bff40804e6fda6ebed7c744c813a` |
| E4 | `E4-muestra-auditoria.txt` | Muestra de la auditoría (10 eventos, solo metadatos) | `07304c70639a02afa4082d14cf0e2a7baa15f93b03934c5dda4078f340e84156` |
| E5 | `E5-bitacora-postgresql-*.log` (5 archivos rotados) y `E5-bitacora-postgresql.log` | Bitácora de PostgreSQL sin secretos, con hash por archivo | `E5-bitacora-postgresql.sha256` (6 hashes) |
| E6 | `E6-mongodb/` | Evidencia de MongoDB copiada del LAB-02, con sus hashes | `E6-mongodb/hashes.sha256` y `09-comparacion.sha256` |

Los hashes de E1 a E4 también están en `evidencias/hashes-E1-E4.sha256`. Los archivos exportados con PowerShell tienen marca BOM UTF-8 y saltos CRLF; el `.gitattributes` del repositorio debe marcarlos como `-text` para que Git no los modifique y los hashes sigan coincidiendo.

Capturas: [E1](../img/Actividad8/E1_confi-reg-vigente.png), [E2](../img/Actividad8/E2_privilegios.png), [E3](../img/Actividad8/E3_mecanismo_auditoria.png), [E4](../img/Actividad8/E4_muestra_auditoria.png), [E5 (5 bitácoras)](../img/Actividad8/E5_5bitacoras.png), [E5 exportada](../img/Actividad8/E5_bitacora_exportada.png), [nombres](../img/Actividad8/Nombre_bitacoras-E5.png), [hashes](../img/Actividad8/Hashes.png), [secretos](../img/Actividad8/0_Secrets.png).

## Resultados
**E1** (6 filas): `log_connections`, `log_disconnections`, `logging_collector` y `log_statement = mod` en `configuration file`; `log_line_prefix = %m [%p] user=%u db=%d app=%a client=%h `; `log_min_error_statement = error` (valor por defecto).

**E2:** `app_ventas | public | clientes | SELECT, UPDATE` y `soporte_ana | public | clientes | SELECT`.

**E3:** `trg_auditoria_clientes | O | clientes`.

**E4:** los eventos 1 a 10: el `UPDATE` de `app_ventas` (evento 1), el alta y baja de Pedro Ruiz (2 y 3), el `UPDATE` masivo (4 a 8) y las altas de los clientes 7 y 8 (9 y 10, 2026-12-04 06:37:29 UTC).

**E5.** Se exportaron todos los archivos de bitácora, no solo el vigente, porque el colector rotó:
| Archivo | Contenido |
|---|---|
| `..._2026-11-29_050917.log` | Solo arranque y apagado (sin eventos de la práctica) |
| `..._2026-11-29_051038.log` | Evidencia del LAB-01 (Actividades 3 a 15) hasta las 09:13:16 UTC |
| `..._2026-11-30_012725.log` | Arranque con **recuperación** tras un apagado no limpio |
| `..._2026-11-30_035433.log` | Arranque y apagado |
| `..._2026-12-04_070147.log` | Evidencia del LAB-03 (COMMENT, registro de cambios, CAM-2026-014), 108 líneas |
| `E5-bitacora-postgresql.log` | Copia **parcial** (72 líneas) del archivo vigente tomada antes que la anterior (08:11 UTC); está en UTF-16 por el redireccionamiento de PowerShell. Las citas del expediente usan la copia completa `..._070147.log` |

Ningún archivo E5 contiene la contraseña del rol temporal (`<REDACTED>` aparece en lugar de ella). Todos los hashes de `E5-bitacora-postgresql.sha256` coinciden con los archivos.

**E6.** Contiene los mismos archivos del LAB-02 (`system-profile-actividad3.json`, `system-profile.json`, `bitacora-mongod.log` y `mongod-docker-logs.log`) con los hashes de `hashes.sha256` (que coinciden con los de `LAB-02/evidencias/hashes.sha256`), y una copia de `09-comparacion.md` con su hash (`9f0b1d7d2be04672ee1fdd40a1b62420dd26c697bc9fa56424abefa01ebc564a`). Capturas de la verificación: [E6_evidencia_mongoDB](../img/Actividad8/E6_evidencia_mongoDB/).

## Preguntas
1. **Compara E2 con la matriz de roles de la Unidad II. ¿Coinciden? Si no, ¿es un hallazgo?** E2 coincide con el escenario del LAB-01 (sección 5): `app_ventas` con `SELECT, UPDATE` y `soporte_ana` con `SELECT`. La Unidad II le asignaba a soporte la **vista enmascarada** para el RFC; E2 muestra que `soporte_ana` tiene `SELECT` directo sobre `public.clientes` (que incluye `rfc`, `telefono` y `correo`). Si la matriz de la Unidad II decía que soporte solo accedería por la vista enmascarada, hay una desviación y es un **hallazgo de severidad Media** (H-09), que debe verificarse contra la matriz.

2. **¿Por qué E4 muestra solo metadatos y no `valores_antes` ni `valores_despues`?** Porque esas columnas contienen el registro completo del cliente (RFC, correo, teléfono). El expediente demuestra que el control funciona (quién, cuándo, qué operación, desde qué aplicación) sin reproducir datos personales: el Error 6 de la guía.

3. **¿Qué evidencia demostraría que E1 estuvo vigente durante todo el periodo revisado y no solo hoy?** E1 es una fotografía de hoy. Lo demuestran las líneas `parameter ... changed to` de la bitácora: en los archivos E5 el último cambio de los parámetros de registro fue `log_statement = 'mod'` (`051038` L46, 2026-11-29 06:35:58 UTC), y no hay cambios posteriores en los cinco archivos. Para un periodo largo haría falta además una exportación periódica de `pg_settings` con hash y la bitácora completa del periodo, sin huecos (los huecos 3 y 4 de `06-conciliacion.md` debilitan esta demostración).