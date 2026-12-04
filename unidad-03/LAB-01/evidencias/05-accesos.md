# Evidencia 05: Accesos exitosos y fallidos

**Estudiante:** Zamora Serrano Irvin Donovan (grupo 4-3)
**Actividad:** 5, Accesos exitosos y fallidos

## Comandos ejecutados (sesión por red)
```powershell
docker exec -it dba-u3-pg psql "postgresql://app_ventas:incorrecta@127.0.0.1/comercial" -c "SELECT 1"
docker exec -it dba-u3-pg psql "postgresql://usuario_inexistente:x@127.0.0.1/comercial" -c "SELECT 1"
docker exec -it dba-u3-pg psql "postgresql://app_ventas:<REDACTED>@127.0.0.1/comercial?application_name=app-ventas-web" -c "SELECT count(*) FROM clientes"
```
Resultados: los dos primeros respondieron `FATAL: password authentication failed`; el tercero devolvió `count = 5`.

Capturas: [intento1](../img/Parte%20A/Actividad5/intento1.png), [intento2](../img/Parte%20A/Actividad5/intento2.png), [intento3](../img/Parte%20A/Actividad5/intento3.png), [consulta-bitacora](../img/Parte%20A/Actividad5/consulta-bitacora.png).

## Líneas de la bitácora (`bitacora-lab01.log`)
```
2026-11-29 06:17:37.131 UTC [294] user=app_ventas db=comercial app=[unknown] client=127.0.0.1 FATAL:  password authentication failed for user "app_ventas"
2026-11-29 06:17:37.131 UTC [294] user=app_ventas db=comercial app=[unknown] client=127.0.0.1 DETAIL:  Connection matched file "/var/lib/postgresql/data/pg_hba.conf" line 119: ...
2026-11-29 06:18:09.739 UTC [303] user=usuario_inexistente db=comercial app=[unknown] client=127.0.0.1 FATAL:  password authentication failed for user "usuario_inexistente"
2026-11-29 06:18:09.739 UTC [303] user=usuario_inexistente db=comercial app=[unknown] client=127.0.0.1 DETAIL:  Role "usuario_inexistente" does not exist.
2026-11-29 06:18:33.089 UTC [311] user=app_ventas ... LOG:  connection authenticated: identity="app_ventas" method=scram-sha-256 (...pg_hba.conf:119)
2026-11-29 06:18:33.089 UTC [311] user=app_ventas ... LOG:  connection authorized: user=app_ventas database=comercial application_name=app-ventas-web
2026-11-29 06:18:33.100 UTC [311] user=app_ventas db=comercial app=app-ventas-web client=127.0.0.1 LOG:  disconnection: session time: 0:00:00.016 ...
```

## Lectura campo por campo (línea 21, intento fallido de `app_ventas`)
| Campo | Valor | Significado |
|---|---|---|
| Fecha y hora | 2026-11-29 06:17:37.131 UTC | Momento del evento, en UTC (en Culiacán eran las 23:17 del día 28) |
| PID | 294 | Proceso del servidor que atendió la conexión; agrupa las líneas de una misma sesión |
| Usuario | app_ventas | Rol con el que se intentó autenticar |
| Base de datos | comercial | Base a la que se intentó entrar |
| Aplicación | [unknown] | La conexión no declaró `application_name` |
| Cliente | 127.0.0.1 | Dirección de origen de la conexión |
| Severidad | FATAL | La conexión fue terminada |
| Mensaje | password authentication failed | Falló la autenticación por contraseña |
| Regla aplicada | pg_hba.conf línea 119 | Regla `host all all 127.0.0.1/32 scram-sha-256` |

## Preguntas
1. **¿El usuario `app_ventas` en el intento fallido prueba que la aplicación intentó entrar?** No. Cualquiera que conozca el nombre del rol puede escribirlo. Lo que prueba es que alguien, desde 127.0.0.1, intentó autenticarse como `app_ventas`. Si varias personas o procesos comparten el rol, la bitácora no los distingue.
2. **¿Qué registra PostgreSQL cuando el rol no existe y por qué no se lo dice al cliente?** Agrega `DETAIL: Role "usuario_inexistente" does not exist.` Al cliente solo le llega "password authentication failed", igual que con una contraseña incorrecta; si el servidor le dijera que el usuario no existe, un atacante podría descubrir qué nombres de rol son válidos.
3. **¿Por qué `app=[unknown]` en el intento fallido y `app=app-ventas-web` en la desconexión?** En los intentos fallidos no se indicó `application_name`. En la conexión exitosa, el nombre se conoce hasta que la sesión termina de establecerse; por eso la línea `connection authorized` aún muestra `[unknown]` y la de `disconnection` ya muestra `app-ventas-web`.
4. **¿Qué patrón sugiere fuerza bruta y cómo contar los intentos fallidos?** Muchas líneas `FATAL` seguidas, para el mismo usuario o para varios, desde la misma IP y en pocos segundos.
```sql
SELECT substring(linea from 'user=([^ ]+)') AS usuario, count(*) AS intentos_fallidos
FROM dba.bitacora
WHERE linea LIKE '%FATAL:%password authentication failed%'
GROUP BY 1
ORDER BY 2 DESC;
```
