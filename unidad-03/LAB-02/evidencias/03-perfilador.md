# Evidencia 03: Perfilador (nivel 2)

**Estudiante:** Zamora Serrano Irvin Donovan (grupo 4-3)
**Actividad:** 3, Activar el perfilador y registrar operaciones

## Comandos ejecutados
Sesión del DBA, en la base `comercial`:
```javascript
db.setProfilingLevel(2)
db.getProfilingStatus()
```
Resultado: `{ was: 2, slowms: 100, sampleRate: 1, ok: 1 }`. (`was` en la llamada a `setProfilingLevel` es el nivel anterior.) La bitácora lo registró así:
```
2026-11-30T00:58:05.926Z conn14 COMMAND "Profiler settings changed"
  from { level: 0, slowms: 100, sampleRate: 1 }  ->  to { level: 2, slowms: 100, sampleRate: 1 }, db: comercial
```
Sesión de la aplicación (`app_ventas`, `app-ventas-web`, iniciada a las 01:00:27 UTC):
```javascript
db.clientes.find({ ciudad: "Culiacán" }, { nombre: 1, ciudad: 1 }).toArray();
db.clientes.updateOne({ _id: 3 }, { $set: { rfc: "GAMA780912XYZ" } });
db.clientes.deleteOne({ _id: 2 });
```
Consulta del perfilador y exportación (`evidencias/system-profile-actividad3.json`, SHA-256 `2390e904…a9a3`, antes de borrar `system.profile` en la Actividad 4):
```javascript
db.system.profile.find({ ns: "comercial.clientes" }, { op: 1, ns: 1, command: 1, user: 1, client: 1, appName: 1, ts: 1, millis: 1, nreturned: 1, nModified: 1, ndeleted: 1 }).sort({ ts: 1 })
```
Capturas: [confi-nivel](../img/Actividad3/confi-nivel.png), [se_app-find](../img/Actividad3/se_app-find.png), [se_app-update](../img/Actividad3/se_app-update.png), [se_app-delete](../img/Actividad3/se_app-delete.png), [se_dba-find1](../img/Actividad3/se_dba-find1.png), [se_dba-find2](../img/Actividad3/se_dba-find2.png), [respaldo](../img/Actividad3/respaldo.png), [respaldo2](../img/Actividad3/respaldo2.png).

## 9.1 Interpretación de los documentos
| # | op | Usuario | Cliente | Aplicación | Momento (UTC) | Qué hizo | Documentos afectados |
|---|---|---|---|---|---|---|---|
| 1 | query | `app_ventas@comercial` | 127.0.0.1 | app-ventas-web | 2026-11-30 01:00:36.875 | `find` con filtro `{ ciudad: "Culiacán" }` y proyección `{ nombre, ciudad }` | `nreturned: 3` |
| 2 | update | `app_ventas@comercial` | 127.0.0.1 | app-ventas-web | 2026-11-30 01:01:13.456 | `updateOne` de `_id: 3`: `$set rfc: "GAMA780912XYZ"` (`multi: false`, `upsert: false`) | `nModified: 1` |
| 3 | remove | `app_ventas@comercial` | 127.0.0.1 | app-ventas-web | 2026-11-30 01:01:37.551 | `deleteOne` con filtro `{ _id: 2 }` (`limit: 1`) | `ndeleted: 1` |

**Observación de codificación:** en el JSON exportado el filtro aparece como `"Culiac├ín"`. Es un problema de codificación del redireccionamiento de PowerShell al guardar el archivo, no del dato en MongoDB. El hash se calculó sobre el archivo tal como quedó exportado.

## Preguntas
1. **¿Puedo saber el RFC anterior con `system.profile`?** No. El documento del `update` solo guarda el filtro (`q: { _id: 3 }`) y el nuevo valor (`$set: { rfc: "GAMA780912XYZ" }`), no el valor previo. Es una diferencia con el disparador de PostgreSQL, que guarda `valores_antes`.
2. **¿Puedo saber qué datos tenía el documento eliminado?** No. El documento `remove` solo contiene el filtro `{ _id: 2 }` y `ndeleted: 1`; no se conserva el contenido del documento borrado (en este caso, Carlos Pérez).
3. **Ventaja y riesgo de que el nivel 2 registre la consulta.** Ventaja: las lecturas dejan rastro (con `log_statement = 'mod'` en PostgreSQL no lo hacían), con usuario, cliente, aplicación y momento. Riesgo: el comando completo se guarda con sus filtros, que pueden contener datos personales (un filtro por RFC o correo); además el nivel 2 cuesta desempeño, consume espacio y `system.profile` es una colección limitada de 1 MB que sobrescribe lo antiguo.
4. **¿Por qué `user` incluye `@comercial`?** Porque en MongoDB un usuario se identifica por nombre **y** base de datos donde se autenticó. `app_ventas@comercial` es distinto de un hipotético `app_ventas@admin`.
