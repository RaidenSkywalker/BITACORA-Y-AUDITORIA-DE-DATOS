# LAB-01 Bitácoras y auditoría del dato en PostgreSQL

**Estudiante:** Zamora Serrano Irvin Donovan<br>
**grupo 4-3**<br>
**Materia:** Gestión de Seguridad y Desempeño de Bases de Datos<br>
**Unidad:** III, Auditoría, trazabilidad y gobierno práctico de datos<br>

## Despliegue (Anexo A)

Equipo con Windows, VS Code, PowerShell y Docker Desktop. Los dos servidores corren en contenedores Docker.

| Servidor | Contenedor | Imagen | Versión | Uso |
|---|---|---|---|---|
| Principal | `dba-u3-pg` | `postgres:16` (oficial) | PostgreSQL 16.15 (Debian 16.15-1.pgdg13+2) | Partes A y B. Continúa en el LAB-03 |
| pgaudit | `dba-u3-pgaudit` | `dba-u3/postgres-pgaudit:16` (Dockerfile en `pgaudit/`) | PostgreSQL 16.16 (Debian 16.16-1.pgdg13+1), pgaudit 16.2 | Parte C (opcional) |

- Base de datos: `comercial`, tabla `clientes`, roles `app_ventas` y `soporte_ana`.
- Sesión de administrador: `docker exec -it dba-u3-pg psql -U postgres -d comercial`
- Sesión por red: `docker exec -it dba-u3-pg psql "postgresql://<usuario>:<REDACTED>@127.0.0.1/comercial?application_name=<app>" -c "..."`. Se ejecuta desde dentro del contenedor, por eso el cliente aparece como `127.0.0.1`.
- Reinicio: `docker restart dba-u3-pg`
- Las marcas de tiempo de la bitácora están en **UTC** (Culiacán es UTC−7).

## Contenido

| Carpeta o archivo | Descripción |
|---|---|
| `sql/` | Scripts 01 a 06 con los comandos de cada actividad |
| `evidencias/01` a `15` | Evidencias de las Actividades 1 a 17, con comando, resultado e interpretación |
| `evidencias/16-pgaudit.md` | Parte C (Actividades 18 y 19) |
| `evidencias/17-exportacion.md` | Exportación de la bitácora e integridad (Actividad 16) |
| `evidencias/18-verificacion-final.md` | Verificación final (sección 26) |
| `evidencias/bitacora-lab01.log` y `.sha256` | Bitácora exportada y su hash |
| `img/` | Capturas de pantalla, por parte y actividad |
| `pgaudit/Dockerfile` | Imagen de la Parte C |
| `informe.md` | Informe final |

## Correspondencia con las actividades

| Evidencia | Actividad |
|---|---|
| 01 | 1 |
| 02 | 2 |
| 03 | 3 |
| 04 | 4 |
| 05 | 5 |
| 06 | 6 |
| 07 | 7 |
| 08 | 8 |
| 09 | 9 |
| 10 | 10 |
| 11 | 11 y 12 |
| 12 | 13 |
| 13 | 14 |
| 14 | 15 |
| 15 | 17 |
| 16 | 18 y 19 |
| 17 | 16 |

## Notas

- La bitácora exportada tiene la contraseña del rol temporal (Actividad 6) sustituida por `<REDACTED>`.
- Hash SHA-256 de `evidencias/bitacora-lab01.log`: `8de928f430c5f5ca9eb03358d38352d0ad1fe9ff7474e13d464a9193877b9ab0`. Se puede comprobar con `Get-FileHash evidencias\bitacora-lab01.log -Algorithm SHA256`.
- Un `.gitattributes` en la raíz del repositorio evita que Git convierta los saltos de línea de la bitácora, para que el hash siga coincidiendo.
- Todas las contraseñas son de práctica y no se reutilizan en otros sistemas.
- El servidor principal rotó su archivo de bitácora después de la exportación, por lo que `dba.bitacora` ya no muestra los eventos de la práctica. La evidencia completa está en `bitacora-lab01.log` (ver `evidencias/18-verificacion-final.md`).