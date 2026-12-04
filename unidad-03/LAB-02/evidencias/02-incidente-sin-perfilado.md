# Evidencia 02: El incidente sin perfilado

**Estudiante:** Zamora Serrano Irvin Donovan (grupo 4-3)
**Actividad:** 2, El incidente sin perfilado

## Comandos ejecutados
Sesión del DBA:
```javascript
db.getProfilingStatus()
```
Resultado: `{ was: 0, slowms: 100, sampleRate: 1, ok: 1 }`. El perfilador está apagado.

Sesión de la aplicación (`app_ventas`, `appName=app-ventas-web`):
```javascript
db.clientes.updateOne({ _id: 3 }, { $set: { rfc: "GAMA780912XXX" } })
```
Resultado: `matchedCount: 1`, `modifiedCount: 1`.

Búsqueda de evidencia (sesión del DBA):
```javascript
db.system.profile.countDocuments()
bitacora().filter(e => JSON.stringify(e).includes("GAMA780912XXX")).length
bitacora().filter(e => JSON.stringify(e).includes("app-ventas-web")).map(e => ({ t: e.t, c: e.c, ctx: e.ctx, msg: e.msg }))
```
Resultados: `0` y `0` (la colección `system.profile` aún no existía y la bitácora no contiene el valor), y una lista de eventos de conexión.

Capturas: [sesion-dba](../img/Actividad2/sesion-dba.png), [sesion-app](../img/Actividad2/sesion-app.png), [evidencia-dba1](../img/Actividad2/evidencia-dba1.png), [evidencia-dba2](../img/Actividad2/evidencia-dba2.png).

## Eventos de conexión de la aplicación (`bitacora-mongod.log`, 2026-11-30, UTC)
| Hora | ctx | Componente | Mensaje |
|---|---|---|---|
| 00:48:47.285 | conn17 | NETWORK / ACCESS | `client metadata` (app-ventas-web) y `Connection not authenticating` |
| 00:48:47.300 | conn18 | ACCESS | `Successfully authenticated`, `app_ventas`, 127.0.0.1:34228, app-ventas-web |
| 00:48:47.317 | conn19 | ACCESS | `Successfully authenticated`, `app_ventas`, 127.0.0.1:34240 |
| 00:48:47.317 | conn20 | ACCESS | `Successfully authenticated`, `app_ventas`, 127.0.0.1:34254 |

La bitácora muestra que la aplicación se conectó y se autenticó, pero no hay rastro de la operación: ni el comando `updateOne` ni el valor `GAMA780912XXX`.

## Preguntas
1. **¿Puedo demostrar qué cambió? ¿Y quién se conectó a esa hora?** No puedo demostrar qué cambió: no hay documento en `system.profile` ni línea de bitácora con la operación o el valor. Sí puedo demostrar que **`app_ventas`, desde 127.0.0.1 y con la aplicación `app-ventas-web`, se conectó y se autenticó a las 00:48:47 UTC**. Es un indicio de presencia, no una prueba de la operación.
2. **¿Por qué mongosh abre varias conexiones para una sola instrucción? ¿Cuál se autentica?** El shell y el driver abren conexiones auxiliares (monitoreo del servidor y de la sesión) además de la que ejecuta la operación. En mi bitácora `conn17` aparece como `Connection not authenticating` y `conn18`, `conn19` y `conn20` se autenticaron como `app_ventas`, por eso la bitácora no permite saber cuál de ellas ejecutó el `updateOne`.

**Nota:** en la bitácora también aparecen eventos `Checking authorization failed` (por ejemplo, `conn18` a las 00:48:47.314) que corresponden a comandos de arranque de mongosh que `app_ventas` no puede ejecutar en la base `admin`. No son un intento de la aplicación de salirse de su rol.
