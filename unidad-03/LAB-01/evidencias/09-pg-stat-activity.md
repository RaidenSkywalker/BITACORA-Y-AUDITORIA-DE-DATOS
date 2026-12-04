# Evidencia 09: Sesiones activas con `pg_stat_activity`

**Estudiante:** Zamora Serrano Irvin Donovan (grupo 4-3)
**Actividad:** 9, Sesiones activas con `pg_stat_activity`

## Comandos ejecutados
Terminal 2 (reporte de larga duración):
```powershell
docker exec -it dba-u3-pg psql "postgresql://soporte_ana:<REDACTED>@127.0.0.1/comercial?application_name=reporte-mensual" -c "SELECT pg_sleep(90)"
```
Terminal 1 (administrador), mientras corría:
```sql
SELECT pid, usename, application_name, client_addr, backend_start, state, left(query, 30) AS query
FROM pg_stat_activity
WHERE backend_type = 'client backend';
```
Resultado observado (fila relevante):
```
 pid |   usename   | application_name | client_addr |         backend_start         | state  |             query
-----+-------------+------------------+-------------+-------------------------------+--------+-------------------------------
 500 | soporte_ana | reporte-mensual  | 127.0.0.1   | 2026-11-29 07:09:38.939484+00 | active | SELECT pg_sleep(90)
```
También aparecían las sesiones de `postgres` (PID 184 activa, 62 y 40 inactivas).

Capturas: [consulta-ps](../img/Parte%20A/Actividad9/consulta-ps.png), [consulta-pg](../img/Parte%20A/Actividad9/consulta-pg.png), [pid-soporte_ana](../img/Parte%20A/Actividad9/pid-soporte_ana.png), [consulta-ps2](../img/Parte%20A/Actividad9/consulta-ps2.png), [consulta-pg2](../img/Parte%20A/Actividad9/consulta-pg2.png), [pid-soporte_ana2](../img/Parte%20A/Actividad9/pid-soporte_ana2.png).

## Líneas de la bitácora para el PID 500 (`bitacora-lab01.log`)
```
2026-11-29 07:09:38.939 UTC [500] ... LOG:  connection received: host=127.0.0.1 port=47500
2026-11-29 07:09:38.944 UTC [500] user=soporte_ana ... LOG:  connection authorized: user=soporte_ana database=comercial application_name=reporte-mensual
2026-11-29 07:11:08.975 UTC [500] user=soporte_ana db=comercial app=reporte-mensual client=127.0.0.1 LOG:  disconnection: session time: 0:01:30.036 ...
```
**Nota:** el reporte se lanzó más de una vez. El primero (PID 471, 07:05:04) terminó a los 90 s; el segundo (PID 490, 07:09:00) lo cancelé a los 26 s y la bitácora lo registró como `ERROR: canceling statement due to user request` con `STATEMENT: SELECT pg_sleep(90)`; el tercero (PID 500) es el que se observó en `pg_stat_activity`.

Después de que terminó el reporte, `pg_stat_activity` ya no mostró la fila de `soporte_ana`; en la bitácora quedó la línea de desconexión con la duración de la sesión (`1:30.036`).

## Preguntas
1. **¿Qué columna relaciona una sesión con sus líneas de bitácora?** El `pid` de `pg_stat_activity`, que es el mismo número que aparece entre corchetes `[ ]` en cada línea de la bitácora (en este caso `[500]`).
2. **Después de que termina el reporte, ¿qué fuente conserva evidencia de que existió?** La bitácora. `pg_stat_activity` es una fotografía del momento: cuando la sesión termina, su fila desaparece, mientras que la bitácora conserva la conexión, la desconexión y la duración.
3. **¿Por qué `client_addr` aparece vacío en la sesión del administrador?** Porque entré por el socket local del propio servidor (`docker exec ... psql -U postgres`), sin dirección IP. En la bitácora aparece como `client=[local]`. La sesión de `soporte_ana` entró por TCP desde 127.0.0.1, por eso sí tiene IP.
