# Evidencia 18: Verificación final (sección 26)

**Estudiante:** Zamora Serrano Irvin Donovan (grupo 4-3)

## Hallazgo previo: `dba.bitacora` ya no lee el archivo de la práctica
Al iniciar la verificación, `SELECT pg_current_logfile();` devolvió `log/postgresql-2026-11-30_012725.log`, un archivo **distinto** al que contiene la práctica (`postgresql-2026-11-29_051038.log`). La vista `dba.bitacora` solo lee el archivo vigente, por eso la consulta que cuenta los eventos de la Parte A devolvió **0 en todas las filas**, aunque los eventos sí ocurrieron y están en el archivo exportado (`bitacora-lab01.log`). Es el límite de la vista que señala la guía (Actividad 2): al rotar el archivo o reiniciar el servidor se empieza uno nuevo.

Capturas: [Parte_A01](../img/Verificacion/Parte_A01.png), [Parte_A03](../img/Verificacion/Parte_A03.png).

## Parte A

**Parámetros** (`dba-u3-pg`) — cumple:
```
        name        |                setting                |       source
--------------------+---------------------------------------+--------------------
 log_connections    | on                                    | configuration file
 log_disconnections | on                                    | configuration file
 log_line_prefix    | %m [%p] user=%u db=%d app=%a client=%h| configuration file
 log_statement      | mod                                   | configuration file
 logging_collector  | on                                    | configuration file
```
Captura: [Parte_A02](../img/Verificacion/Parte_A02.png).

**Eventos en la bitácora.** Conteos obtenidos aplicando las mismas expresiones regulares de la verificación al archivo exportado `bitacora-lab01.log` (copia del archivo `postgresql-2026-11-29_051038.log`):

| Evento | Conteo | Líneas de ejemplo |
|---|---|---|
| Acceso fallido: contraseña incorrecta | 1 | L21 |
| Acceso fallido: usuario inexistente | 1 | L24 |
| Acceso exitoso de `app_ventas` | 6 | L29, L40, … |
| Desconexión de `app_ventas` | 6 | L30, L41, … |
| GRANT | 1 | L32 |
| REVOKE | 3 | L31, L81, L119 |
| ALTER TABLE | 4 | L33, L149, L153, L155 |
| UPDATE de `app_ventas` desde 127.0.0.1 | 2 | L50 (teléfono), L128 (RFC) |
| Error de permisos | 3 | L58, L133, L147 |
| Cambio de configuración (`parameter ... changed to`) | 5 | L14–17, L46 |

Para repetir esta verificación desde SQL sobre el archivo correcto (no sobre el vigente), se puede leer el archivo por nombre en lugar de usar `dba.bitacora`:
```sql
WITH b AS (
  SELECT linea FROM regexp_split_to_table(pg_read_file('log/postgresql-2026-11-29_051038.log'), E'\n') AS linea
)
SELECT 'acceso fallido: contraseña' AS evento, count(*) FROM b WHERE linea ~ '^20.*FATAL: +password authentication failed for user "app_ventas"'
UNION ALL SELECT 'acceso fallido: usuario inexistente', count(*) FROM b WHERE linea ~ '^20.*FATAL: +password authentication failed for user "usuario_inexistente"'
UNION ALL SELECT 'acceso exitoso', count(*) FROM b WHERE linea ~ '^20.*user=app_ventas.*connection authorized'
UNION ALL SELECT 'desconexión', count(*) FROM b WHERE linea ~ '^20.*user=app_ventas.*disconnection'
UNION ALL SELECT 'GRANT', count(*) FROM b WHERE linea ~ '^20.*statement: GRANT'
UNION ALL SELECT 'REVOKE', count(*) FROM b WHERE linea ~ '^20.*statement: REVOKE'
UNION ALL SELECT 'ALTER TABLE', count(*) FROM b WHERE linea ~ '^20.*statement: ALTER TABLE'
UNION ALL SELECT 'UPDATE de app_ventas', count(*) FROM b WHERE linea ~ '^20.*user=app_ventas.*client=127.0.0.1.*statement: UPDATE'
UNION ALL SELECT 'error de permisos', count(*) FROM b WHERE linea ~ '^20.*ERROR: +permission denied'
UNION ALL SELECT 'cambio de configuración', count(*) FROM b WHERE linea ~ '^20.*parameter ".*" changed to';
```

## Parte B (`dba-u3-pg`)
```
 auditoria | postgres | postgres=UC/postgres |        -- esquema sin acceso para PUBLIC
 trg_auditoria_clientes | O                           -- disparador habilitado
 DELETE | 1    INSERT | 1    UPDATE | 6               -- operaciones auditadas
 app_ventas | app-ventas-web | 127.0.0.1               -- evento 1
```
| Comprobación | Resultado |
|---|---|
| El esquema `auditoria` no tiene acceso para PUBLIC | Cumple: solo aparece `postgres=UC/postgres` |
| El disparador está habilitado (`tgenabled = O`) | Cumple |
| La auditoría contiene al menos un UPDATE, un INSERT y un DELETE | Cumple: 6, 1 y 1 |
| El UPDATE de `app_ventas` muestra `usuario_sesion = app_ventas` | Cumple |
| La bitácora registra la desactivación y reactivación del disparador | Cumple en el archivo exportado: 3 líneas (L149 intento de `app_ventas`, L153 `DISABLE`, L155 `ENABLE`). La consulta sobre `dba.bitacora` devolvió 0 por el cambio de archivo explicado arriba |

Capturas: [Parte_B01](../img/Verificacion/Parte_B01.png), [Parte_B02](../img/Verificacion/Parte_B02.png).

## Parte C (`dba-u3-pgaudit`)
```
 extname | extversion          pgaudit | 16.2
 shared_preload_libraries     pgaudit
 lectura_rfc | lectura_ciudad       2 | 0
```
| Comprobación | Resultado |
|---|---|
| pgaudit aparece en `pg_extension` y en `shared_preload_libraries` | Cumple (versión 16.2) |
| La lectura de `rfc` aparece como `AUDIT: OBJECT,...,READ` y la de `nombre, ciudad` no | Cumple: `lectura_rfc = 2` (las pruebas se ejecutaron dos veces) y `lectura_ciudad = 0` |

Capturas: [Parte_C01](../img/Verificacion/Parte_C01.png), [Parte_C02](../img/Verificacion/Parte_C02.png).
