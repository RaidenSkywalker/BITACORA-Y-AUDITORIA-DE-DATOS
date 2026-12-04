# Evidencia 02: Colector de bitácora y vista `dba.bitacora`

**Estudiante:** Zamora Serrano Irvin Donovan (grupo 4-3)
**Actividad:** 2, Que el servidor administre su propia bitácora

## Comandos ejecutados
```sql
ALTER SYSTEM SET logging_collector = on;
SELECT name, setting, pending_restart FROM pg_settings WHERE name = 'logging_collector';
```
Resultado: `setting = off` y `pending_restart = t` (valor guardado, pendiente de reinicio).

Reinicio del servicio desde PowerShell:
```powershell
docker restart dba-u3-pg
```
Después del reinicio:
```sql
SELECT name, setting, source FROM pg_settings WHERE name = 'logging_collector';
SELECT pg_current_logfile();
```
Resultado: `logging_collector = on` (origen `configuration file`) y una ruta relativa al directorio de datos con el patrón `log/postgresql-2026-11-29_HHMMSS.log`. El primer archivo del colector fue `postgresql-2026-11-29_050917.log`.

Lectura del archivo desde el motor y creación de la vista:
```sql
CREATE SCHEMA dba;
REVOKE ALL ON SCHEMA dba FROM PUBLIC;
CREATE VIEW dba.bitacora AS
SELECT t.n AS num, t.linea
FROM regexp_split_to_table(pg_read_file(pg_current_logfile()), E'\n')
  WITH ORDINALITY AS t(linea, n)
WHERE t.linea <> '';
```
Script completo: `sql/01-colector-y-vista.sql`.

Capturas: [activa-collector](../img/Parte%20A/Actividad2/activa-collector.png), [reinicio](../img/Parte%20A/Actividad2/reinicio.png), [leer-linea](../img/Parte%20A/Actividad2/leer-linea.png), [vista](../img/Parte%20A/Actividad2/vista.png), [ultimas-10-lineas](../img/Parte%20A/Actividad2/ultimas-10-lineas.png).

## Observación sobre los archivos de bitácora
El servidor se reinició dos veces en pocos minutos (05:09:17 y 05:10:38 UTC), por lo que `pg_ls_logdir()` listó dos archivos:

| Archivo | Tamaño | Contenido |
|---|---|---|
| `postgresql-2026-11-29_050917.log` | 1352 bytes | Solo arranque y apagado del servidor (13 líneas), sin eventos de la práctica |
| `postgresql-2026-11-29_051038.log` | 23096 bytes al revisarlo | Archivo vigente: aquí quedó toda la evidencia de las Actividades 3 a 15 |

## Interpretación
1. **¿Por qué `logging_collector` requiere reinicio y `log_statement` solo recarga?** El colector es un proceso aparte que el proceso principal debe lanzar al arrancar. Con una recarga solo se vuelven a leer parámetros que pueden cambiar sin crear ni detener procesos, como el nivel de sentencias que se registra.
2. **Ventaja y riesgo de leer la bitácora con SQL.** La ventaja es que funciona igual en cualquier despliegue (nativo, VM, contenedor) y permite filtrar con SQL sin acceso al sistema operativo. El riesgo es que `pg_read_file` lee cualquier archivo que pueda leer el proceso del servidor y la vista expone el contenido completo de la bitácora (que puede tener contraseñas) a quien tenga acceso al esquema.
3. **¿Quién debería poder consultar `dba.bitacora`?** Solo el administrador o quien custodie la evidencia. Por eso el esquema `dba` se creó con `REVOKE ALL ... FROM PUBLIC`, y `pg_read_file` por defecto solo la puede usar un superusuario.
