# Evidencia 07: Cambios de privilegios, el límite más importante

**Estudiante:** Zamora Serrano Irvin Donovan (grupo 4-3)
**Actividad:** 7, Cambios de privilegios: control compensatorio

## Comandos ejecutados (sesión del DBA)
1. Primera instantánea de privilegios:
```javascript
db.getSiblingDB("auditoria").instantaneas_privilegios.insertOne({
  momento: new Date(),
  tomada_por: db.runCommand({ connectionStatus: 1 }).authInfo.authenticatedUsers,
  usuarios: db.getUsers().users.map(u => ({ user: u.user, db: u.db, roles: u.roles }))
})
```
2. Perfilador a nivel 2 y rol adicional para la aplicación:
```javascript
db.setProfilingLevel(2)
db.grantRolesToUser("app_ventas", [{ role: "dbAdmin", db: "comercial" }])
```
3. Búsqueda de evidencia del cambio:
```javascript
db.system.profile.countDocuments({ "command.grantRolesToUser": { $exists: true } })
bitacora().filter(e => JSON.stringify(e).includes("grantRoles")).length
```
Resultado: **`0` y `0`**. No hay evidencia del cambio en ninguna de las dos fuentes. Lo confirma el análisis de los archivos exportados: ninguna de las 453 líneas de `bitacora-mongod.log` contiene `grantRoles`, y `system-profile.json` no tiene ninguna operación de privilegios.
4. Segunda instantánea (repitiendo el `insertOne`) y comparación:
```javascript
db.getSiblingDB("auditoria").instantaneas_privilegios.find({}, { _id: 0 }).sort({ momento: 1 })
```
5. Restablecer el filtro del perfilador y revocar el rol:
```javascript
db.revokeRolesFromUser("app_ventas", [{ role: "dbAdmin", db: "comercial" }])
db.setProfilingLevel(1, { filter: { op: { $in: ["insert", "update", "remove"] } } })
```
Capturas: [Se_dba-Instant](../img/Actividad7/Se_dba-Instant.png), [Se_dba-confi_priv](../img/Actividad7/Se_dba-confi_priv.png), [evidencia-cambio](../img/Actividad7/evidencia-cambio.png), [antes](../img/Actividad7/antes.png), [despues](../img/Actividad7/despues.png), [restablecer-filtro](../img/Actividad7/restablecer-filtro.png).

## Comparación de instantáneas
| Instantánea | Momento (UTC) | Tomada por | Roles de `app_ventas` |
|---|---|---|---|
| 1 (antes) | 2026-11-30 02:25:54.537 | `admin@admin` | `readWrite` en `comercial` |
| 2 (después) | 2026-11-30 02:29:32.767 | `admin@admin` | `dbAdmin` y `readWrite` en `comercial` |

Eventos relacionados en la bitácora: a las 02:26:42.377 (`conn14`) el perfilador pasó a nivel 2, **antes** del `grantRolesToUser`, y a pesar de eso el cambio de privilegios no quedó en `system.profile`. A las 02:31:09.013 el filtro se restableció (nivel 2 a nivel 1 con filtro).

| Pregunta | ¿La instantánea responde? |
|---|---|
| ¿Cambiaron los privilegios de `app_ventas`? | **Sí** |
| ¿Qué rol se agregó? | **Sí:** `dbAdmin` en `comercial` |
| ¿Quién lo agregó? | **No.** `tomada_por` dice quién tomó la instantánea, no quién concedió el rol |
| ¿Cuándo exactamente? | **No**, solo que ocurrió entre 02:25:54.537 y 02:29:32.767 UTC (una ventana de 3 min 38 s) |

## Preguntas
1. **¿Por qué un cambio de privilegios es uno de los eventos auditables más importantes?** Porque los privilegios definen todo lo que un usuario puede hacer: un rol agregado de forma indebida (aquí, `dbAdmin` para la aplicación de la tienda) amplía la superficie de ataque y puede abrir la puerta a cambios que luego ya no se podrán detectar ni atribuir.
2. **¿Con qué frecuencia tomaría instantáneas? ¿Qué factores influyen?** Con la frecuencia que permita la ventana de riesgo aceptada: por ejemplo cada hora o cada día, y siempre antes y después de un cambio autorizado. Influyen la criticidad de los datos, cuántos usuarios y cambios hay, el tiempo máximo que Dirección tolera sin detectar un cambio indebido y el costo de almacenamiento y de revisión.
3. **¿Quién debería poder escribir en `auditoria.instantaneas_privilegios`?** Solo el proceso o rol de auditoría designado, separado del DBA que administra los privilegios y de las aplicaciones, que no deberían poder escribir ahí. Para el resto, solo lectura; así quien cambia privilegios no puede alterar la evidencia de esos cambios.
4. **Cómo comunicaría esta limitación a Dirección (tres líneas):** "En MongoDB Community no podemos saber quién cambió los privilegios de un usuario ni a qué hora exacta: solo detectamos que cambiaron comparando fotografías periódicas. Este control compensatorio no equivale a una auditoría y no protege contra un administrador con control total. Para atribuir estos cambios habría que evaluar la auditoría nativa de Enterprise o Atlas, o definir controles organizativos."

**El control compensatorio detecta el cambio pero no lo atribuye, y no sustituye la auditoría nativa.**
