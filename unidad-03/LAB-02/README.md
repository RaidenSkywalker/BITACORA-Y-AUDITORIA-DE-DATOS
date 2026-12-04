# LAB-02 Trazabilidad en MongoDB Community

**Estudiante:** Zamora Serrano Irvin Donovan<br> 
**grupo 4-3**<br>
**Materia:** Gestión de Seguridad y Desempeño de Bases de Datos<br>
**Unidad:** III, Auditoría, trazabilidad y gobierno práctico de datos<br>

## Despliegue (Anexo A)

Equipo con Windows, VS Code, PowerShell y Docker Desktop.

| Elemento | Valor |
|---|---|
| Contenedor | `dba-u3-mongo` |
| Imagen | `mongo:7` (oficial, **Community**) |
| Versión del servidor | MongoDB **7.0.48** (Ubuntu 22.04) |
| Cliente | mongosh 2.14.3 |
| Arranque | `docker run --name dba-u3-mongo -p 27017:27017 -d mongo:7 --auth` |
| Configuración efectiva | `{ net: { bindIp: '*' }, security: { authorization: 'enabled' } }` |
| Bitácora | Salida estándar del proceso (`docker logs`); sin `systemLog` en archivo |
| Reinicio | `docker restart dba-u3-mongo` |

- Sesión del DBA: `docker exec -it dba-u3-mongo mongosh "mongodb://admin:<REDACTED>@127.0.0.1:27017/comercial?authSource=admin"`
- Sesión de la aplicación: `mongosh "mongodb://app_ventas:<REDACTED>@127.0.0.1:27017/comercial?appName=app-ventas-web"`
- Usuarios: `admin` (rol `root`, base `admin`) y `app_ventas` (`readWrite` en `comercial`).
- Las marcas de tiempo están en **UTC** (Culiacán es UTC−7).

## Contenido

| Carpeta o archivo | Descripción |
|---|---|
| `evidencias/01` a `10` | Una evidencia por actividad, con comando, resultado e interpretación |
| `evidencias/system-profile-actividad3.json` | Perfilador de la Actividad 3 (query, update, remove) |
| `evidencias/system-profile.json` | Estado final de `system.profile` |
| `evidencias/bitacora-mongod.log` | `getLog` exportado (453 eventos) |
| `evidencias/mongod-docker-logs.log` | Salida del contenedor (`docker logs`) |
| `evidencias/hashes.sha256` | SHA-256 de los cuatro archivos exportados |
| `scripts/` | `comandos-mongosh.js` (resumen de comandos) y scripts de exportación |
| `img/` | Capturas de pantalla, por actividad |
| `informe.md` | Informe final |

## Notas

- **MongoDB Community no tiene auditoría nativa.** Este laboratorio usa el perfilador y la bitácora de mongod, y el control compensatorio de instantáneas de privilegios, sin presentarlos como equivalentes a ella.
- Los hashes de `evidencias/hashes.sha256` coinciden con los archivos del repositorio. Los archivos exportados con PowerShell tienen BOM UTF-8 y saltos CRLF; el `.gitattributes` del repositorio los marca como `-text` para que Git no los modifique.
- Todas las contraseñas son de práctica y se sustituyen por `<REDACTED>` en las evidencias.
- Este laboratorio es insumo del LAB-03: la limitación de auditoría documentada aquí aparece como riesgo en el expediente.
