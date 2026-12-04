# Evidencia 04: Reducir el volumen con un filtro

**Estudiante:** Zamora Serrano Irvin Donovan (grupo 4-3)
**Actividad:** 4, Reducir el volumen con un filtro

## Comandos ejecutados (sesión del DBA)
```javascript
db.setProfilingLevel(0)
db.system.profile.drop()
db.setProfilingLevel(1, { filter: { op: { $in: ["insert", "update", "remove"] } } })
db.getProfilingStatus()
```
Antes de borrar `system.profile` se exportó lo registrado en la Actividad 3 (`evidencias/system-profile-actividad3.json`), para no perder la evidencia. La bitácora registró los cambios (`Profiler settings changed`, `conn14`):
```
2026-11-30T01:13:00.217Z  nivel 2 -> 0
2026-11-30T01:13:23.461Z  nivel 0 -> 1, filter { op: { $in: [ "insert", "remove", "update" ] } }
2026-11-30T01:13:32.361Z  nivel 1 -> 1 (mismo filtro, reaplicado)
```
Sesión de la aplicación (iniciada a las 01:16:44 UTC):
```javascript
db.clientes.find({ _id: 1 }).toArray(); db.clientes.updateOne({ _id: 1 }, { $set: { telefono: "6670000000" } })
db.system.profile.find({}, { op: 1, ns: 1, user: 1, appName: 1, "command.q": 1, "command.u": 1, ts: 1 })
```
Resultado: **solo aparece la operación `update`** (`evidencias/system-profile.json`):
```json
{ "op": "update", "ns": "comercial.clientes",
  "command": { "q": { "_id": 1 }, "u": { "$set": { "telefono": "6670000000" } } },
  "ts": { "$date": "2026-11-30T01:17:56.282Z" }, "client": "127.0.0.1",
  "appName": "app-ventas-web", "user": "app_ventas@comercial" }
```
Capturas: [Se_dba-confi-nivel](../img/Actividad4/Se_dba-confi-nivel.png), [Se_app-find](../img/Actividad4/Se_app-find.png), [Se_app-update](../img/Actividad4/Se_app-update.png), [Se_dba-syst](../img/Actividad4/Se_dba-syst.png).

## Preguntas
1. **¿Qué perdí de evidencia al aplicar el filtro? ¿Qué gané?** Perdí las lecturas (el `find` de `_id: 1` ya no quedó registrado) y cualquier otro tipo de operación o comando. Gané menos volumen: `system.profile` es una colección limitada de 1 MB y con el filtro dura mucho más antes de sobrescribirse, cuesta menos desempeño y guarda menos filtros de consulta con datos personales.
2. **¿Qué filtro usaría si solo interesaran operaciones sobre `clientes`?** Uno por espacio de nombres, por ejemplo `db.setProfilingLevel(1, { filter: { ns: "comercial.clientes", op: { $in: ["insert", "update", "remove"] } } })`.
