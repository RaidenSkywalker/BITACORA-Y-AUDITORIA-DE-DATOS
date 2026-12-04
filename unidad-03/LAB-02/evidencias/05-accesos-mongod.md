# Evidencia 05: Accesos en la bitácora de mongod

**Estudiante:** Zamora Serrano Irvin Donovan (grupo 4-3)
**Actividad:** 5, Accesos en la bitácora de mongod

## Comandos ejecutados
Dos intentos fallidos (a las 01:23 UTC):
```powershell
mongosh "mongodb://app_ventas:<REDACTED>@127.0.0.1:27017/comercial" --quiet --eval "db.clientes.countDocuments()"          # contraseña incorrecta
mongosh "mongodb://usuario_inexistente:x@127.0.0.1:27017/comercial" --quiet --eval "db.clientes.countDocuments()"
```
Ambos respondieron `MongoServerError: Authentication failed.`

Sesión del DBA:
```javascript
bitacora().filter(e => e.c === "ACCESS" && e.msg === "Failed to authenticate")
  .map(e => ({ t: e.t, id: e.id, ctx: e.ctx, user: e.attr.user, client: e.attr.client, error: e.attr.error, result: e.attr.result, app: e.attr.doc.application.name }))
```
Resultado en `bitacora-mongod.log`:
| Hora (UTC) | ctx | Usuario | Cliente | Error | result | `isSpeculative` | Aplicación |
|---|---|---|---|---|---|---|---|
| 01:23:32.395 | conn38 | `app_ventas` | 127.0.0.1:60374 | `AuthenticationFailed: SCRAM authentication failed, storedKey mismatch` | 18 | true | mongosh 2.14.3 |
| 01:23:44.827 | conn40 | `usuario_inexistente` | 127.0.0.1:35326 | `UserNotFound: Could not find user "usuario_inexistente" for db "comercial"` | 11 | true | mongosh 2.14.3 |
| 01:23:44.829 | conn40 | `usuario_inexistente` | 127.0.0.1:35326 | (mismo error) | 11 | false | mongosh 2.14.3 |

Como el usuario inexistente produjo dos líneas (`isSpeculative: true` y `false`), hay que **contar intentos, no líneas**: son **2 intentos fallidos**, no 3.

Último acceso exitoso de la aplicación:
```
01:16:44.054  conn35  app_ventas  127.0.0.1:32870  result 0  app-ventas-web   (Successfully authenticated)
```
Capturas: [intentos_fallidos](../img/Actividad5/intentos_fallidos.png), [Se_dba-bitacora1](../img/Actividad5/Se_dba-bitacora1.png), [Se_dba-bitacora2](../img/Actividad5/Se_dba-bitacora2.png), [Se_dbs-exitoso](../img/Actividad5/Se_dbs-exitoso.png).

## Preguntas
1. **¿Qué campo distingue un acceso fallido de uno exitoso?** El mensaje (`msg`: `Failed to authenticate` frente a `Successfully authenticated`) y el campo `attr.result`: `0` es éxito; `18` (`AuthenticationFailed`) y `11` (`UserNotFound`) son fallos.
2. **Diferencia entre contraseña incorrecta y usuario inexistente.** La bitácora distingue `AuthenticationFailed: ... storedKey mismatch` (el usuario existe, la contraseña no coincide) de `UserNotFound` (el usuario no existe). El cliente recibe el mismo `Authentication failed.` en ambos casos para no revelar a un atacante qué nombres de usuario son válidos; la diferencia solo queda para el administrador.
3. **¿Por qué la aplicación del intento fallido es `mongosh 2.14.3` y no `app-ventas-web`?** Porque en las cadenas de conexión de los intentos fallidos no incluí `appName`; sin él, el driver informa su valor por defecto (el nombre y versión de mongosh). `app-ventas-web` solo aparece cuando la cadena lo declara, como en el acceso exitoso.
