# Evidencia 04: Catálogo mínimo de datos

**Estudiante:** Zamora Serrano Irvin Donovan (grupo 4-3)<br>
**Actividad:** 4, Catálogo mínimo de datos<br>
**Script:** `sql/03-inventario-tablas.sql`

## Información técnica obtenida del motor
Con `ANALYZE` y una consulta a `pg_class`/`pg_namespace` (tablas, `relkind = 'r'`):
| Esquema | Tabla | Propietario técnico | Filas estimadas | Tamaño | Descripción |
|---|---|---|---|---|---|
| auditoria | cambios_clientes | postgres | -1 | 32 kB | (sin comentario) |
| public | clientes | postgres | -1 | 24 kB | Clientes de Comercializadora Norte. Propietario: Gerencia Comercial. Custodio: DBA. Clasificación: confidencial (contiene datos personales). |

> **Nota.** En la captura `filas_estimadas` aparece en `-1`: las estadísticas no estaban calculadas cuando se ejecutó la consulta. Con `ANALYZE` previo (como en el script) debe mostrar las filas reales. Este valor es de inventario y se estudia en la Unidad IV. `gobierno.solicitudes_cambio` se creó en la Actividad 7 (después de esta consulta) y las colecciones de MongoDB pertenecen a otro motor.

`propietario_tecnico = postgres` es el propietario del objeto **en el motor**, no el propietario del dato en la organización. La consulta solo lista tablas; por eso la vista `dba.bitacora` (propietario técnico `postgres`) no aparece y se inventarió con una consulta aparte (`relkind = 'v'`):

| Esquema | Vista | Propietario técnico |
|---|---|---|
| dba | bitacora | postgres |

Capturas: [Tablas_motor](../img/Actividad4/Tablas_motor.png), [Vistas](../img/Actividad4/Vistas.png).

## Catálogo
Ubicación con el formato `servidor / base / esquema.objeto`. Servidores: `dba-u3-pg` (contenedor Docker, PostgreSQL 16.15) y `dba-u3-mongo` (contenedor Docker, MongoDB 7.0.48).

| ID | Conjunto de datos | Motor | Ubicación | Propietario | Custodio | Clasificación | Datos personales | Finalidad | Conservación | Diccionario |
|---|---|---|---|---|---|---|---|---|---|---|
| CAT-01 | Clientes | PostgreSQL 16 | `dba-u3-pg` / comercial / public.clientes | Gerencia Comercial | DBA | Confidencial | Sí | Facturación, contacto y analítica comercial | Según POL-03 | `diccionario-clientes.csv` |
| CAT-02 | Auditoría de clientes | PostgreSQL 16 | `dba-u3-pg` / comercial / auditoria.cambios_clientes | Seguridad de la información | DBA | Confidencial | Sí (guarda el registro completo en `valores_antes` y `valores_despues`) | Evidencia de cambios sobre `clientes` | Ver `05-conservacion.md` | Estructura en `sql/04-esquema-auditoria.sql` (LAB-01) |
| CAT-03 | Registro de cambios | PostgreSQL 16 | `dba-u3-pg` / comercial / gobierno.solicitudes_cambio | Comité de cambios | DBA | Interna | No (nombres de áreas) | Evidencia de POL-06 | Según POL-03 | Comentario en el motor (COMMENT de la tabla) |
| CAT-04 | Clientes (tienda) | MongoDB 7 | `dba-u3-mongo` / comercial / clientes | Gerencia de Comercio Electrónico | DBA | Confidencial | Sí | Operación de la tienda en línea | Según POL-03 | No existe (pendiente: MongoDB no tiene esquema fijo; el diccionario debe construirlo el propietario) |
| CAT-05 | Perfilado | MongoDB 7 | `dba-u3-mongo` / comercial / system.profile | Seguridad de la información | DBA | Confidencial | Sí (guarda comandos con filtros y valores) | Trazabilidad de operaciones | Ver `05-conservacion.md` | No aplica (colección del sistema) |
| CAT-06 | Bitácora de PostgreSQL | PostgreSQL 16 | `dba-u3-pg` / archivos del colector (`log/`) y vista `dba.bitacora` | Seguridad de la información | DBA | Confidencial | Sí (sentencias con datos y, en su origen, secretos) | Evidencia de accesos, cambios y errores | Ver `05-conservacion.md` | Formato descrito en LAB-01, sección 4.7 |
| CAT-07 | Instantáneas de privilegios | MongoDB 7 | `dba-u3-mongo` / auditoria / instantaneas_privilegios | Seguridad de la información | DBA | Confidencial | No (usuarios y roles, no clientes) | Control compensatorio de cambios de privilegios | Ver `05-conservacion.md` | No aplica |

## Preguntas
1. **¿Por qué CAT-02 y CAT-05 contienen datos personales aunque su propósito sea la auditoría?** CAT-02 guarda el registro completo (`to_jsonb(OLD/NEW)`) de cada cambio en `clientes`, con RFC, correo y teléfono, incluso de clientes que ya fueron eliminados (Pedro Ruiz, evento 3). CAT-05 guarda los comandos ejecutados con sus filtros y valores; por ejemplo, el `update` de la Actividad 4 del LAB-02 guardó `$set: { telefono: "6670000000" }` y el `find` con `ciudad: "Culiacán"`. Una copia de datos personales conserva su sensibilidad, sea cual sea su propósito.

2. **¿Qué pasa si CAT-01 y CAT-04 tienen propietarios distintos y el RFC de un cliente difiere entre ambos motores?** Nadie tiene autoridad para decidir cuál valor es el correcto: cada propietario puede defender el suyo, y el DBA, que solo custodia, no debe decidir. Hay riesgo de facturar con un RFC erróneo, y habría que escalar a una instancia que resuelva el conflicto (por ejemplo, definir cuál es la fuente de verdad del RFC), con folio de cambio.

3. **¿Qué información del catálogo cambia con más frecuencia y quién debe actualizarla?** Las filas estimadas, el tamaño y los usuarios autorizados cambian más; también cambian propietarios y clasificación cuando cambia la organización, y aparecen conjuntos nuevos (como CAT-03). Lo técnico lo actualiza el custodio (el DBA, con la consulta de `sql/03-inventario-tablas.sql`); la propiedad y la clasificación, el propietario; y todo debe revisarse cada trimestre y con cada cambio aprobado (POL-06).
