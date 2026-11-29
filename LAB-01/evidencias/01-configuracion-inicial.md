# Evidencia 01: Configuración inicial de registro

**Estudiante:** Zamora Serrano Irvin Donovan (grupo 4-3)
**Actividad:** 1, Revisar la configuración de registro por defecto

## Comando ejecutado
```sql
SELECT name, setting, source FROM pg_settings
WHERE name IN ('log_destination', 'logging_collector', 'log_directory', 'log_filename',
 'log_connections', 'log_disconnections', 'log_line_prefix',
 'log_statement', 'log_min_error_statement', 'log_timezone') ORDER BY name;
```

## Resultado obtenido
(pega aquí la tabla que te dio psql)

## Interpretación
1. ¿Se registra quién se conecta? 
2. ¿Se registran los UPDATE? Mira log_statement. Con el valor none no se registra ninguna sentencia.
3. ¿La línea incluye usuario o IP? Mira log_line_prefix. Si solo trae %m [%p], aparecen la hora y el PID, pero ni el usuario (%u) ni la IP (%h). La consecuencia es que una línea podría decir qué pasó pero no quién lo hizo.
4. ¿Qué zona horaria y por qué importa? Mira log_timezone. Si es UTC, tus eventos tendrán una hora distinta a la de tu reloj local (Culiacán va varias horas detrás de UTC). Al reconstruir una cronología hay que saber en qué zona están las marcas de tiempo, o se mezclan eventos de distintas fuentes en un orden equivocado.
5. Con logging_collector = off, ¿quién decide dónde termina la bitácora? PostgreSQL escribe a stderr y el destino final lo decide quien lo despliega, en tu caso Docker. Ahora se manda a la salida del contenedor, y PostgreSQL no administra sus propios archivos