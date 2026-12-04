# Evidencia 08: Conservación, exportar antes de perder

**Estudiante:** Zamora Serrano Irvin Donovan (grupo 4-3)
**Actividad:** 8, Conservación: exportar antes de perder

## 14.1 El nivel del perfilador no sobrevive al reinicio
Después de exportar, se reinició el contenedor (`docker restart dba-u3-mongo`). En el arranque la bitácora registró el aviso de las 02:52:52 UTC. En una sesión nueva del DBA:
```javascript
db.getProfilingStatus()        // { was: 0, slowms: 100, sampleRate: 1, ok: 1 }
db.system.profile.countDocuments()   // 2
bitacora().length              // 81
```
- El nivel volvió a **0**, aunque antes del reinicio estaba en 1 con filtro. No se aplicó configuración persistente (`operationProfiling.mode`) en un archivo de mongod.
- Los **2 documentos** registrados siguen en `system.profile`.
- `bitacora().length` pasó de **453 eventos** (los exportados antes del reinicio) a **81**: la memoria de `getLog` se vació.

Capturas: [restart1](../img/contenedor/restart1.png), [restart2](../img/contenedor/restart2.png), [verificacion](../img/Actividad8/verificacion.png).

## 14.2 y 14.3 Exportaciones
Se hicieron con scripts de mongosh (carpeta `scripts/`) y se guardaron en `evidencias/`:
| Archivo | Contenido | Tamaño |
|---|---|---|
| `system-profile-actividad3.json` | Perfilador de la Actividad 3: 1 `query`, 1 `update`, 1 `remove` de `app_ventas` | 1482 bytes |
| `system-profile.json` | Estado final de `system.profile`: el `update` de `telefono` (Act. 4) y una operación `command` del propio DBA al exportar | 637 bytes |
| `bitacora-mongod.log` | `getLog` global: 453 eventos JSON, de 2026-11-30 00:27:10 a 02:40:29 UTC | 184300 bytes |
| `mongod-docker-logs.log` | Salida del contenedor (`docker logs`), que contiene la historia del arranque | 185307 bytes |

Se exportaron `system-profile-actividad3.json` **antes** de borrar `system.profile` (Actividad 4); `system-profile.json` por sí solo no contendría el `query` ni el `remove`.

Hashes SHA-256 (`evidencias/hashes.sha256`), comprobados contra los archivos del repositorio:
```
2390e904a2a1370136816d3d0b3690deff54532c6fe5aae0812c26bebcf1a9a3  system-profile-actividad3.json
3bab521450e2e3c3dcba6b045c5b36844bc8ff2634d78418bc4ab812c8ed298e  system-profile.json
e0c08c2750e470d73594b6436e545ead8898ec1054d816295cd780b4e6e19489  bitacora-mongod.log
319c65f16778532544e6e5e0de83a4fea6d520fa04cc20049a36a16f7b4eacb0  mongod-docker-logs.log
```
Capturas: [export-profile-final](../img/Actividad8/export-profile-final.png), [export-bitacora](../img/Actividad8/export-bitacora.png), [calcula-hashes](../img/Actividad8/calcula-hashes.png), [bitacora_actual](../img/Actividad8/bitacora_actual.png).

**Notas:** los archivos exportados con PowerShell llevan marca BOM UTF-8 y saltos de línea CRLF, y muestran el texto "Culiacán" como `Culiac├ín` por la codificación. Para que Git no convierta los saltos de línea y el hash siga coincidiendo, el `.gitattributes` del repositorio debe marcar estos archivos como `-text`.

## Preguntas
1. **Tres formas en que la evidencia puede perderse sin que nadie la borre deliberadamente.** (1) `system.profile` es una colección limitada de 1 MB: cuando se llena, sobrescribe los documentos más antiguos. (2) La memoria de `getLog` se vacía al reiniciar el servidor (de 453 a 81 eventos en mi caso). (3) El nivel del perfilador no persiste: tras el reinicio volvió a 0 y se dejaron de registrar operaciones sin que nadie lo apagara. También puede perderse si se recrea el contenedor.
2. **¿Por qué el tamaño de 1 MB es un problema de conservación y no solo de espacio?** Porque la sobrescritura es silenciosa: con volumen alto, la evidencia de hace unas horas desaparece sola, y no se podrá demostrar un cambio detectado después. El periodo que se puede revisar lo decide el volumen de operaciones, no una política de retención.
3. **¿Por qué `getLog` sirve para interpretar pero no para conservar?** Solo guarda los 1024 eventos más recientes, en memoria, y se vacía al reiniciar. Sirve para consultar e interpretar en el momento, pero la conservación requiere exportar o escribir la bitácora en archivo (`systemLog.destination: file`).
