# Evidencia 04: Configuración de la bitácora

**Estudiante:** Zamora Serrano Irvin Donovan (grupo 4-3)
**Actividad:** 4, Configurar la bitácora

## Comandos ejecutados
```sql
ALTER SYSTEM SET log_connections = on;
ALTER SYSTEM SET log_disconnections = on;
ALTER SYSTEM SET log_line_prefix = '%m [%p] user=%u db=%d app=%a client=%h ';
ALTER SYSTEM SET log_statement = 'ddl';
SELECT pg_reload_conf();
```
Script: `sql/02-configuracion-bitacora.sql`.

## Verificación
```sql
SELECT name, setting, source, sourcefile FROM pg_settings
WHERE name IN ('log_connections', 'log_disconnections', 'log_line_prefix', 'log_statement');
```
En una primera consulta, `log_connections` seguía en `off` con origen `default`, mientras que `log_line_prefix` y `log_statement` ya mostraban los valores nuevos. La razón es que `log_connections` y `log_disconnections` solo aplican al abrir una sesión nueva. Al cerrar y volver a abrir psql, los cuatro parámetros aparecieron con `source = configuration file` y `sourcefile = /var/lib/postgresql/data/postgresql.auto.conf`.

Capturas: [conf-bitacora](../img/Parte%20A/Actividad4/conf-bitacora.png), [reload-bitacora](../img/Parte%20A/Actividad4/reload-bitacora.png), [verificar-bitacora](../img/Parte%20A/Actividad4/verificar-bitacora.png), [6-lineas](../img/Parte%20A/Actividad4/6-lineas.png).

## Líneas de la bitácora (`bitacora-lab01.log`, líneas 14 a 17)
```
2026-11-29 05:40:23.178 UTC [1] LOG:  parameter "log_connections" changed to "on"
2026-11-29 05:40:23.178 UTC [1] LOG:  parameter "log_disconnections" changed to "on"
2026-11-29 05:40:23.178 UTC [1] user= db= app= client= LOG:  parameter "log_line_prefix" changed to "%m [%p] user=%u db=%d app=%a client=%h "
2026-11-29 05:40:23.178 UTC [1] user= db= app= client= LOG:  parameter "log_statement" changed to "ddl"
```

## Análisis
1. Los `ALTER SYSTEM` no aparecen en la bitácora, porque cuando se ejecutaron `log_statement` todavía valía `none`.
2. Sí aparece el cambio de configuración (`parameter ... changed to ...`), que es un evento de tipo *Configuración*.
3. Mi propia sesión de administrador también quedó registrada: consultar la bitácora deja rastro.

## Preguntas
1. **¿Por qué el proceso que registra el cambio es el principal y no mi sesión?** Porque quien relee el archivo de configuración al recibir la señal de recarga es el proceso principal del servidor (PID 1 en el contenedor), no la sesión que ejecutó `pg_reload_conf()`. Por eso las líneas llevan `[1]` y no el PID de mi sesión (184). También se ve la línea `received SIGHUP, reloading configuration files`.
2. **¿Qué pasaría con `ALTER SYSTEM SET log_statement = 'none'`? ¿Quedaría rastro?** Sí, en dos lugares: la propia sentencia se registraría (si el nivel vigente es `ddl` o `mod`), y la recarga dejaría la línea `parameter "log_statement" changed to "none"`. Esto se comprobó en la Actividad 7 con el cambio a `mod` (líneas 44 y 46). Aun así, quien controle el servidor podría intentar alterar los archivos de bitácora.
3. **¿Por qué no editar `postgresql.auto.conf` a mano?** Lo administra el servidor. Un error de formato puede impedir el arranque, se saltan las validaciones de `ALTER SYSTEM` y el cambio no queda como sentencia registrada.
