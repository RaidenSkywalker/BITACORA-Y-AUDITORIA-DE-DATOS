# Evidencia 15: Cronología y respuestas a Dirección

**Estudiante:** Zamora Serrano Irvin Donovan (grupo 4-3)
**Actividad:** 17, Reconstruir la cronología y responder a Dirección
**Fuentes:** `bitacora-lab01.log` (líneas citadas como "bit. L#") y `auditoria.cambios_clientes` ("aud. #")
**Zona horaria:** todas las horas están en UTC (Culiacán = UTC−7). Fecha: 2026-11-29.

## Cronología

| # | Hora (UTC) | Usuario | Cliente | Tipo | Qué ocurrió | ¿Exitoso? | Fuente |
|---|---|---|---|---|---|---|---|
| 1 | Antes de 05:40 | desconocido | 3 | Datos | UPDATE del RFC a `GAMA780912XXX` (Act. 3) | Sí | **Hueco:** sin bitácora de conexiones ni sentencias |
| 2 | 05:40:23 | servidor (PID 1) | — | Configuración | Se activan `log_connections`, `log_disconnections`, nuevo `log_line_prefix` y `log_statement = ddl` | Sí | bit. L14–17 |
| 3 | 06:17:37 | app_ventas | — | Acceso | Intento con contraseña incorrecta desde 127.0.0.1 | No | bit. L21 |
| 4 | 06:18:09 | usuario_inexistente | — | Acceso | Intento con un rol que no existe | No | bit. L24 |
| 5 | 06:18:33 | app_ventas | — | Acceso | Conexión correcta desde `app-ventas-web` | Sí | bit. L29 |
| 6 | 06:26:01 | postgres | — | Privilegio | REVOKE UPDATE a `soporte_ana` | Sí | bit. L31 |
| 7 | 06:26:10 | postgres | — | Privilegio | GRANT UPDATE a `app_ventas` | Sí | bit. L32 |
| 8 | 06:26:20 | postgres | — | Estructura | ALTER TABLE: se agrega la columna `segmento` | Sí | bit. L33 |
| 9 | 06:27:28 | postgres | — | Privilegio | CREATE ROLE `rol_temporal` con contraseña (`<REDACTED>`) | Sí | bit. L34 |
| 10 | 06:27:38 | postgres | — | Privilegio | DROP ROLE `rol_temporal` | Sí | bit. L35 |
| 11 | 06:33:37 | app_ventas | 3 | Datos | Conexión de `app_ventas`; el UPDATE a `GAMA780912XYZ` (Act. 7, nivel `ddl`) no quedó registrado | Sí (conexión) | bit. L38–41. **Hueco:** la sentencia no aparece |
| 12 | 06:35:43 | postgres | — | Configuración | `ALTER SYSTEM SET log_statement = 'mod'` | Sí | bit. L44 |
| 13 | 06:35:58 | servidor (PID 1) | — | Configuración | `log_statement` cambia a `mod` | Sí | bit. L46 |
| 14 | 06:38:07 | app_ventas | 3 | Datos | UPDATE del teléfono a `6679990000` | Sí | bit. L50 |
| 15 | 06:55:11 | soporte_ana | 5 | Error | Intenta `DELETE`: permission denied | No | bit. L57–59 |
| 16 | 06:56:32 | postgres | — | Error | `DROP ROLE soporte_ana` rechazado: el rol tiene privilegios | No | bit. L61–64 |
| 17 | 07:09:27 | soporte_ana | — | Error | Se cancela por petición del usuario un `pg_sleep(90)` | No | bit. L73–74 |
| 18 | 07:19:52 | postgres | — | Privilegio | REVOKE ALL sobre el esquema `auditoria` a PUBLIC | Sí | bit. L81 |
| 19 | 07:33:13 | postgres | — | Privilegio | REVOKE ALL sobre la función del disparador a PUBLIC | Sí | bit. L119 |
| 20 | 07:37:41 | app_ventas | 3 | Datos | UPDATE del RFC: `XYZ` a `ZZZ`, desde 127.0.0.1 | Sí | aud. 1; bit. L128 |
| 21 | 07:37:48 | app_ventas | — | Error | Intenta leer `auditoria.cambios_clientes`: permission denied | No | bit. L133–134 |
| 22 | 07:52:15 | postgres | 6 | Datos | INSERT de Pedro Ruiz | Sí | aud. 2; bit. L138 |
| 23 | 07:52:32 | postgres | 6 | Datos | DELETE de Pedro Ruiz | Sí | aud. 3; bit. L140 |
| 24 | 08:11:16 | app_ventas | — | Error | Intenta borrar la auditoría: permission denied | No | bit. L146–148 |
| 25 | 08:11:16 | app_ventas | — | Error | Intenta desactivar el disparador: must be owner | No | bit. L149–151 |
| 26 | 08:14:07 | postgres | — | Estructura | `DISABLE TRIGGER trg_auditoria_clientes` | Sí | bit. L153 |
| 27 | 08:14:07 | postgres | 3 | Datos | UPDATE del RFC a `GAMA780912GHI`, **sin registro en la auditoría** | Sí | solo bit. L154 |
| 28 | 08:14:07 | postgres | — | Estructura | `ENABLE TRIGGER trg_auditoria_clientes` | Sí | bit. L155 |
| 29 | 08:20:34 | soporte_ana | 3 | Datos | Conexión y lectura de nombre, RFC y teléfono; la lectura no dejó registro | Sí | bit. L158–161 (solo conexión). **Hueco:** la lectura no aparece |
| 30 | 08:21:20 | postgres | 1 a 5 | Datos | UPDATE masivo `segmento = 'regular'` (1 línea de bitácora, 5 filas de auditoría) | Sí | bit. L162; aud. 4–8 |

Cubre los seis tipos de evento: acceso, privilegio, estructura, datos, error y configuración.

## Respuestas a Dirección (solo con evidencia)

**1. ¿Quién cambió el RFC?**

| Cambio | Respuesta |
|---|---|
| Actividad 3 (`XXX`) | **No hay evidencia.** No existía registro de conexiones ni de sentencias, ni el disparador |
| Actividad 7 (`XYZ`) | **No hay evidencia directa de la sentencia.** La bitácora (L38–41) muestra que `app_ventas` se conectó a las 06:33:37 desde `app-ventas-web`, pero con `log_statement = ddl` el UPDATE no se registró. La conexión es un indicio, no una prueba |
| Actividad 12 (`ZZZ`) | **`app_ventas`**, desde 127.0.0.1, aplicación `app-ventas-web`, a las 07:37:41 UTC (aud. 1 y bit. L128) |
| Actividad 14 (`GHI`) | **`postgres`**, sesión local, a las 08:14:07 UTC (bit. L154). La auditoría no lo registró. `app_ventas` también intentó desactivar el disparador (L149–151) pero fracasó; no hizo este cambio |

**2. ¿Quién cambió el teléfono?** `app_ventas`, a las 06:38:07 UTC, desde 127.0.0.1 con `app-ventas-web` (bit. L50). El valor anterior del teléfono: **No hay evidencia**, porque entonces no existía auditoría y la bitácora no guarda valores previos.

**3. ¿Hubo intentos de acceso fallidos?** Sí, dos, ambos desde 127.0.0.1: el rol `app_ventas` con contraseña incorrecta (06:17:37, L21) y `usuario_inexistente` (06:18:09, L24). El `user=` solo prueba que alguien intentó autenticarse con ese nombre, no que fuera la aplicación. Los demás errores (filas 15, 16, 21, 24 y 25) son de autorización, no de acceso.

**4. ¿Qué valor tenía el RFC antes de cada cambio?**

| Cambio | Valor anterior |
|---|---|
| Actividad 3 | **No hay evidencia registrada.** Conozco `GHI` por el script de preparación, pero es contexto y no un registro del servidor |
| Actividad 7 | **No hay evidencia registrada** |
| Actividad 12 | `GAMA780912XYZ`, según `valores_antes` del evento 1. Esto también prueba que el RFC valía `XYZ`, es decir, que el cambio de la Actividad 7 ocurrió, aunque no dice quién lo hizo |
| Actividad 14 | **Sin registro directo.** El evento 1 terminó en `ZZZ` y el evento 8 empieza en `GHI`; que el valor anterior fuera `ZZZ` es una **inferencia**, no un dato registrado |

**Huecos declarados:** filas 1 (cambio `XXX`), 11 (cambio `XYZ`) y 29 (lectura de `soporte_ana`). No se estimó ninguna hora para ellos.
