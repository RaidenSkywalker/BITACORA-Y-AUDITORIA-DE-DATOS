# Evidencia 01: Configuración inicial de registro

**Estudiante:** Zamora Serrano Irvin Donovan (grupo 4-3)
**Actividad:** 1, Revisar la configuración de registro por defecto
**Servidor:** `dba-u3-pg` (contenedor Docker, imagen `postgres:16`, PostgreSQL 16.15)

## Comando ejecutado
```sql
SELECT name, setting, source FROM pg_settings
WHERE name IN ('log_destination', 'logging_collector', 'log_directory', 'log_filename',
 'log_connections', 'log_disconnections', 'log_line_prefix',
 'log_statement', 'log_min_error_statement', 'log_timezone') ORDER BY name;
```

## Resultado obtenido
```
          name           |            setting             |       source
-------------------------+--------------------------------+--------------------
 log_connections         | off                            | default
 log_destination         | stderr                         | default
 log_directory           | log                            | default
 log_disconnections      | off                            | default
 log_filename            | postgresql-%Y-%m-%d_%H%M%S.log | default
 logging_collector       | off                            | default
 log_line_prefix         | %m [%p]                        | default
 log_min_error_statement | error                          | default
 log_statement           | none                           | default
 log_timezone            | Etc/UTC                        | configuration file
(10 rows)
```
Captura: [config.png](../img/Parte%20A/Actividad1/config.png)

## Interpretación
1. **¿Se registra quién se conecta?** No. `log_connections` y `log_disconnections` están en `off`, así que ninguna conexión deja línea en la bitácora.
2. **¿Se registran los UPDATE?** No. `log_statement = none` no registra ninguna sentencia, ni de datos ni de estructura.
3. **¿La línea incluye usuario o IP?** No. El prefijo `%m [%p]` solo trae la hora y el PID. Faltan `%u`, `%d`, `%a` y `%h`, de modo que una línea podría decir qué ocurrió pero no quién lo hizo ni desde dónde.
4. **¿En qué zona horaria se registran los eventos y por qué importa?** En UTC (`Etc/UTC`). Culiacán va 7 horas detrás de UTC, así que un evento de las 22:40 locales aparece como las 05:40 del día siguiente. Al reconstruir una cronología hay que saber en qué zona está cada marca de tiempo, o se mezclan fuentes en el orden equivocado.
5. **Con `logging_collector = off`, ¿quién decide dónde termina la bitácora?** El mecanismo con que se desplegó el servidor. PostgreSQL solo escribe a `stderr`; en mi caso el destino lo decide Docker (la salida del contenedor), y PostgreSQL no administra archivos propios.
