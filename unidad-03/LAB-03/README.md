# LAB-03 Políticas prácticas, gobierno de datos y evidencias

**Estudiante:** Zamora Serrano Irvin Donovan (grupo 4-3)<br>
**Materia:** Gestión de Seguridad y Desempeño de Bases de Datos<br>
**Unidad:** III, Auditoría, trazabilidad y gobierno práctico de datos (temas 3.2, 3.3 y 3.4)

## Despliegue

Equipo con Windows, VS Code, PowerShell y Docker Desktop. Este laboratorio trabaja sobre el **mismo servidor** del LAB-01 y usa como referencia el servidor MongoDB del LAB-02.

| Servidor | Contenedor | Versión | Uso |
|---|---|---|---|
| PostgreSQL | `dba-u3-pg` (imagen `postgres:16`) | PostgreSQL 16.15 | Base `comercial` con los esquemas `public`, `auditoria`, `dba` y `gobierno` |
| MongoDB (referencia) | `dba-u3-mongo` (imagen `mongo:7`, Community) | MongoDB 7.0.48 | Evidencias copiadas del LAB-02 en `evidencias/E6-mongodb/` |

- Sesión de administrador: `docker exec -it dba-u3-pg psql -U postgres -d comercial`
- Los scripts se ejecutan desde `LAB-03/` con `Get-Content .\sql\<archivo>.sql | docker exec -i dba-u3-pg psql -U postgres -d comercial`. Están escritos sin acentos a propósito, porque PowerShell los altera al enviar el archivo a psql.
- Las marcas de tiempo de las bitácoras están en **UTC** (Culiacán es UTC−7).
- **Periodo revisado:** del 2026-11-29 al 2026-12-04.

## Contenido

| Carpeta o archivo | Descripción |
|---|---|
| `EXPEDIENTE.md` | Expediente de auditoría interna (evidencia oficial de la Unidad III) |
| `evidencias/01` a `06` | Evidencias de las Actividades 1, 2, 3, 4, 5 y 7 |
| `evidencias/07-evidencias-tecnicas.md` | E1 a E6 con sus hashes (Actividad 8) |
| `evidencias/08-reflexion.md` | Preguntas de reflexión |
| `evidencias/E1` a `E4`, `E5-*`, `E6-mongodb/` | Evidencias técnicas generadas |
| `evidencias/diccionario-clientes.csv` | Diccionario de datos exportado |
| `evidencias/hashes-E1-E4.sha256` | Hashes de E1 a E4 y de los diccionarios |
| `politicas/POL-01` a `POL-06` | Seis políticas prácticas de datos |
| `sql/01` a `04` | Scripts de las Actividades 1, 3, 4 y 7 |
| `img/` | Capturas de pantalla, por actividad |

## Correspondencia con las actividades

| Actividad | Entrega |
|---|---|
| 1 Calidad de datos | `evidencias/01-calidad.md`, `sql/01-verificaciones-calidad.sql` |
| 2 Responsables | `evidencias/02-responsables.md` |
| 3 Diccionario | `evidencias/03-diccionario.md`, `sql/02-comentarios-diccionario.sql`, `diccionario-clientes.csv` |
| 4 Catálogo | `evidencias/04-catalogo.md`, `sql/03-inventario-tablas.sql` |
| 5 Conservación | `evidencias/05-conservacion.md` |
| 6 Políticas | `politicas/POL-01` a `POL-06` |
| 7 Registro de cambios | `evidencias/06-conciliacion.md`, `sql/04-registro-cambios.sql` |
| 8 Evidencias técnicas | `evidencias/E1` a `E6`, `07-evidencias-tecnicas.md` |
| 9 Expediente | `EXPEDIENTE.md` |

## Notas

- La matriz de responsables (`02-responsables.md`) y los periodos de conservación (`05-conservacion.md`) son una **propuesta razonada**: deben ajustarse a la matriz de la Unidad II y a lo que confirme el área jurídica.
- Los hashes SHA-256 se calcularon sobre los archivos tal como se exportaron (con BOM UTF-8 y saltos CRLF). El `.gitattributes` del repositorio los marca como `-text` para que Git no los modifique.
- Los archivos E5 no contienen la contraseña del rol temporal: aparece como `<REDACTED>`.
- Todas las contraseñas son de práctica y no se reutilizan en otros sistemas.