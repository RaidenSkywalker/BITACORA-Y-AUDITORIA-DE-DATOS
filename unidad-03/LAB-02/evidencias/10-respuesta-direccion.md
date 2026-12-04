# Evidencia 10: Respuesta a Dirección

**Estudiante:** Zamora Serrano Irvin Donovan (grupo 4-3)
**Actividad:** 10, Responder a Dirección
**Fuentes:** `bitacora-mongod.log`, `system-profile-actividad3.json`, `system-profile.json` y las instantáneas de privilegios. Horas en UTC (Culiacán = UTC−7).

## 1. ¿Quién cambió el RFC de María García?
| Cambio | Respuesta |
|---|---|
| **Actividad 2** (`GAMA780912XXX`, perfilador apagado) | **No hay evidencia con esta edición.** Con el perfilador en nivel 0 no se creó ningún documento en `system.profile`, y la bitácora de mongod no registra operaciones de datos, solo conexiones. Solo hay un indicio: `app_ventas` se conectó y se autenticó a las 00:48:47 UTC desde 127.0.0.1 con `app-ventas-web` (conn18 a conn20) |
| **Actividad 3** (`GAMA780912XYZ`, perfilador en nivel 2) | **`app_ventas@comercial`**, según `system.profile` (`op: update`, `q: { _id: 3 }`, `$set: { rfc: "GAMA780912XYZ" }`, `nModified: 1`) |

## 2. ¿Cuándo y desde qué aplicación?
- **Actividad 3:** 2026-11-30 **01:01:13.456 UTC** (2026-11-29 18:01 en Culiacán), desde el cliente **127.0.0.1**, aplicación **`app-ventas-web`**.
- **Actividad 2:** **No hay evidencia** de cuándo se ejecutó la operación; solo la conexión de las 00:48:47 UTC.

## 3. ¿Qué valor tenía antes?
**No hay evidencia con esta edición.** El perfilador guarda el comando con el valor nuevo (`$set`), no el valor anterior, y la bitácora de mongod no registra valores. Que antes del cambio de la Actividad 3 el RFC valiera `GAMA780912XXX` es una **inferencia** a partir de mi propio comando de la Actividad 2, no un dato registrado por el servidor.

## 4. ¿Cambió alguien los privilegios de `app_ventas`?
**Sí, pero no se puede atribuir.** Las instantáneas muestran que `app_ventas` pasó de `readWrite` (02:25:54.537 UTC) a `readWrite` + `dbAdmin` en `comercial` (02:29:32.767 UTC). **No hay evidencia con esta edición de quién lo hizo ni de la hora exacta:** ni `system.profile` ni la bitácora tienen rastro del `grantRolesToUser` (0 y 0, aun con el perfilador en nivel 2). Solo se sabe que ocurrió dentro de esa ventana de 3 min 38 s. La instantánea registra quién la tomó (`admin`), no quién concedió el rol.

## Resumen
| Pregunta | Act. 2 | Act. 3 | Privilegios |
|---|---|---|---|
| ¿Quién? | Sin evidencia | `app_ventas@comercial` | Sin evidencia |
| ¿Cuándo? | Sin evidencia (solo conexión 00:48:47) | 01:01:13.456 UTC | Entre 02:25:54 y 02:29:32 UTC |
| ¿Desde qué aplicación? | Sin evidencia | `app-ventas-web` (127.0.0.1) | Sin evidencia |
| ¿Valor anterior? | Sin evidencia | Sin evidencia | `readWrite` (instantánea 1) |

Detectar un cambio no es lo mismo que atribuirlo: con Community puedo detectar algunos cambios (instantáneas), pero atribuirlos solo es posible cuando el perfilador estaba activo.
