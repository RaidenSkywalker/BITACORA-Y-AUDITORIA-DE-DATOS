# Evidencia 16: pgaudit (Parte C, opcional)

**Estudiante:** Zamora Serrano Irvin Donovan (grupo 4-3)
**Actividades:** 18, Instalar y cargar pgaudit · 19, Auditoría de objeto sobre columnas sensibles

## Despliegue
La imagen oficial `postgres:16` no incluye pgaudit, así que construí una imagen derivada (`pgaudit/Dockerfile`) y creé un **servidor aparte** (`dba-u3-pgaudit`) para no tocar `dba-u3-pg`, que continúa en el LAB-03.
```dockerfile
FROM postgres:16
RUN apt-get update \
 && apt-get install -y --no-install-recommends postgresql-16-pgaudit \
 && rm -rf /var/lib/apt/lists/*
```
```powershell
docker build -t dba-u3/postgres-pgaudit:16 .
docker run --name dba-u3-pgaudit -e POSTGRES_PASSWORD=<REDACTED> -e POSTGRES_DB=comercial -d dba-u3/postgres-pgaudit:16
```
Como es un servidor nuevo, repetí la preparación: cambio de `trust` a `scram-sha-256` en `pg_hba.conf`, tabla `clientes` con sus 5 datos, roles `app_ventas` y `soporte_ana` con sus privilegios.

Capturas: [Dockerfile](../img/Parte%20A/contenedor/Dockerfile.png), [New-Conteiner](../img/Parte%20A/contenedor/New-Conteiner.png), [db-audit](../img/Parte%20A/contenedor/db-audit.png).

## Actividad 18: carga de la biblioteca
1. `SELECT name, default_version FROM pg_available_extensions WHERE name = 'pgaudit';` mostró la extensión disponible.
2. `CREATE EXTENSION pgaudit;` falló con `ERROR: pgaudit must be loaded via shared_preload_libraries`: el paquete estaba instalado pero la biblioteca no estaba cargada.
3. Se configuró y se reinició el contenedor:
```sql
ALTER SYSTEM SET shared_preload_libraries = 'pgaudit';
ALTER SYSTEM SET logging_collector = on;
ALTER SYSTEM SET log_line_prefix = '%m [%p] user=%u db=%d app=%a client=%h ';
SELECT pg_reload_conf();
SELECT name, setting, pending_restart FROM pg_settings WHERE name IN ('shared_preload_libraries', 'logging_collector');
```
Ambos parámetros mostraron `pending_restart = t` hasta reiniciar (`docker restart dba-u3-pgaudit`). Después: `SHOW shared_preload_libraries` devolvió `pgaudit` y `CREATE EXTENSION pgaudit;` funcionó. La versión instalada es `pgaudit 16.2` (la guía menciona 16.1, que corresponde a su servidor de verificación). El servidor de este contenedor es PostgreSQL 16.16.
Además de lo que pide la guía, activé el colector y el prefijo de línea en este servidor porque pgaudit no incluye el usuario en sus campos: se obtiene del prefijo.

Capturas: [ext-pgaudit](../img/Parte%20C/Actividad18/ext-pgaudit.png), [create-ext](../img/Parte%20C/Actividad18/create-ext.png), [library-load](../img/Parte%20C/Actividad18/library-load.png), [schema](../img/Parte%20C/Actividad18/schema.png).

## Actividad 19: auditoría de objeto
```sql
CREATE ROLE auditor_datos NOLOGIN;
GRANT SELECT (rfc, telefono), UPDATE (rfc, telefono) ON clientes TO auditor_datos;
ALTER SYSTEM SET pgaudit.log = 'role, ddl';
ALTER SYSTEM SET pgaudit.role = 'auditor_datos';
ALTER SYSTEM SET pgaudit.log_relation = on;
SELECT pg_reload_conf();
```
Pruebas como `app_ventas` (tres consultas y dos actualizaciones) y un `GRANT SELECT ON clientes TO soporte_ana` como administrador. Las pruebas se ejecutaron **dos veces** (PID 83 y PID 94), por eso hay 7 entradas y no 4. Resultado de `SELECT num, linea FROM dba.bitacora WHERE linea LIKE '%AUDIT:%' ORDER BY num;`:
```
22 | 2026-11-29 20:45:43.562 UTC [83] user=app_ventas db=comercial app=app-ventas-web client=127.0.0.1 LOG:  AUDIT: OBJECT,1,1,READ,SELECT,TABLE,public.clientes,"SELECT nombre, rfc FROM clientes WHERE id = 3",<not logged>
23 | 2026-11-29 20:45:43.563 UTC [83] user=app_ventas ... LOG:  AUDIT: OBJECT,2,1,READ,SELECT,TABLE,public.clientes,SELECT * FROM clientes WHERE id = 4,<not logged>
24 | 2026-11-29 20:46:38.762 UTC [83] user=app_ventas ... LOG:  AUDIT: OBJECT,3,1,WRITE,UPDATE,TABLE,public.clientes,UPDATE clientes SET rfc = 'LOAA850315XXX' WHERE id = 1,<not logged>
30 | 2026-11-29 20:47:25.711 UTC [94] user=app_ventas ... (mismas tres entradas de objeto: líneas 30, 31 y 32)
33 | 2026-11-29 20:48:59.028 UTC [54] user=postgres db=comercial app=psql client=[local] LOG:  AUDIT: SESSION,1,1,ROLE,GRANT,TABLE,,GRANT SELECT ON clientes TO soporte_ana;,<not logged>
```
No aparecieron `SELECT nombre, ciudad ...` ni `UPDATE ... ciudad ...`.

Capturas: [rol-auditor](../img/Parte%20C/Actividad19/rol-auditor.png), [confi-rol](../img/Parte%20C/Actividad19/confi-rol.png), [veri-confi-rol](../img/Parte%20C/Actividad19/veri-confi-rol.png), [prueba-app_ventas](../img/Parte%20C/Actividad19/prueba-app_ventas.png), [Grant-ana](../img/Parte%20C/Actividad19/Grant-ana.png), [bitacora-audit](../img/Parte%20C/Actividad19/bitacora-audit.png), [verificacion-pgaudit](../img/Parte%20C/Actividad19/verificacion-pgaudit.png).

## Preguntas
1. **¿Por qué no apareció `SELECT nombre, ciudad ...` y sí `SELECT * ...`?** `auditor_datos` solo tiene privilegios sobre `rfc` y `telefono`, y pgaudit registra la operación cuando toca columnas sobre las que ese rol tiene permiso. `nombre, ciudad` no toca ninguna; `SELECT *` incluye ambas.
2. **¿Por qué no apareció `UPDATE ... ciudad`?** Mismo criterio aplicado a escritura: `ciudad` no está entre las columnas con `UPDATE` concedido al rol auditor.
3. **Diferencia de volumen frente a `log_statement = 'all'`.** Con `all` se registraría cada sentencia de cada tabla, incluida la de `nombre, ciudad`. Con auditoría de objeto, de 5 sentencias de prueba solo 3 generaron entrada, y el volumen depende solo de las columnas elegidas.
4. **pgaudit no audita de forma confiable a los superusuarios (README oficial). ¿Qué implica para la separación de funciones?** Es la misma lección de la Actividad 14: quien tiene control total puede evadir el mecanismo. Quien administra el servidor no debe custodiar su propia auditoría, y los registros deben enviarse a un sistema externo que ese administrador no controle.

## Observaciones
- El usuario no aparece dentro del campo `AUDIT:`; sale del prefijo de línea (`user=app_ventas ... client=127.0.0.1`).
- pgaudit guarda el texto de la sentencia con sus valores literales (por ejemplo `'LOAA850315XXX'`), de modo que también puede acumular datos sensibles en la bitácora.
