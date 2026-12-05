# Evidencia 03: Diccionario de datos operativo

**Estudiante:** Zamora Serrano Irvin Donovan (grupo 4-3)<br>
**Actividad:** 3, Diccionario de datos operativo dentro del motor<br>
**Scripts y archivos:** `sql/02-comentarios-diccionario.sql`, `evidencias/diccionario-clientes.csv`, `evidencias/diccionario-clientes-antes-CAM-2026-014.csv`

## COMMENT en el motor
Se documentó la tabla `clientes` y sus columnas con `COMMENT` (11 sentencias: la tabla y las columnas `id`, `nombre`, `correo`, `rfc`, `edad`, `telefono`, `ciudad`, `codigo_postal`, `fecha_alta`, `segmento`). Después del cambio CAM-2026-014 se agregó el comentario de `canal_alta`, de modo que **todas las columnas de `clientes` tienen comentario**. Los textos no llevan acentos a propósito: PowerShell los altera al enviar el archivo a psql.

El diccionario se consulta combinando `information_schema.columns` y `col_description`, y se exportó a CSV con `psql --csv` (`evidencias/diccionario-clientes.csv`, 11 columnas). El archivo `diccionario-clientes-antes-CAM-2026-014.csv` conserva el estado anterior al cambio (10 columnas): permite comparar el diccionario antes y después de CAM-2026-014.

Capturas: [COMMENT1](../img/Actividad3/COMMENT1.png), [COMMENT2](../img/Actividad3/COMMENT2.png), [Consulta_dicc1](../img/Actividad3/Consulta_dicc1.png), [Consulta_dicc2](../img/Actividad3/Consulta_dicc2.png), [exportar_csv](../img/Actividad3/exportar_csv.png), [Comment_bitacora](../img/Actividad3/Comment_bitacora.png).

## Diccionario estructural (desde el motor)
| Columna | Tipo | Longitud | Acepta nulos |
|---|---|---|---|
| id | bigint | | NO |
| nombre | character varying | 120 | NO |
| correo | character varying | 150 | NO |
| telefono | character varying | 20 | SÍ |
| rfc | character varying | 13 | SÍ |
| edad | integer | | SÍ |
| ciudad | character varying | 80 | SÍ |
| codigo_postal | character varying | 10 | SÍ |
| fecha_alta | date | | SÍ |
| segmento | character varying | 20 | SÍ |
| canal_alta | character varying | 20 | SÍ |

## Información que el motor no conoce
| Columna | Clasificación (Unidad II) | Finalidad | Control aplicado | ¿Cambios auditados? | Regla de calidad |
|---|---|---|---|---|---|
| id | Interno (no personal) | Identificar el registro | Llave primaria generada por el sistema | Sí, LAB-01 Parte B | Único y no nulo |
| nombre | Dato personal (identificador directo) | Identificación y facturación | Privilegios por rol (E2) | Sí, LAB-01 Parte B | No nulo |
| correo | Dato personal | Notificaciones al cliente | Privilegios por rol (E2) | Sí, LAB-01 Parte B | Formato de correo; único (C1, C4) |
| telefono | Dato personal | Contacto y soporte | Privilegios por rol (E2); pgaudit con rol auditor (LAB-01 Parte C, solo en `dba-u3-pgaudit`) | Sí, LAB-01 Parte B | 10 dígitos (C6) |
| rfc | Dato personal | Facturación | Vista enmascarada para soporte (U2); pgaudit con rol auditor (Parte C) | Sí, LAB-01 Parte B | Formato del RFC y no nulo (C2, C3) |
| edad | Dato personal | Analítica agregada | Privilegios por rol (E2) | Sí, LAB-01 Parte B | Rango 18 a 120 (C5) |
| ciudad | Dato personal (cuasi-identificador) | Analítica agregada y logística | Privilegios por rol (E2) | Sí, LAB-01 Parte B | No vacío |
| codigo_postal | Dato personal (cuasi-identificador) | Analítica agregada y envíos | Privilegios por rol (E2) | Sí, LAB-01 Parte B | 5 dígitos (C7) |
| fecha_alta | Interno | Cálculo del periodo de retención | Valor por defecto `CURRENT_DATE` | Sí, LAB-01 Parte B | No futura |
| segmento | Interno | Analítica comercial | Privilegios por rol (E2) | Sí, LAB-01 Parte B | Valores del catálogo comercial |
| canal_alta | Interno | Saber por qué canal se registró el cliente | Privilegios por rol (E2); creada con CAM-2026-014 | Sí, LAB-01 Parte B | Valores del catálogo comercial |

**Observación (documentación).** `fecha_alta` es de tipo `date`, pero su comentario dice "Fecha y hora de alta". Es una inconsistencia menor que se registra como hallazgo en el expediente (H-10).

## Preguntas
1. **¿Qué ventaja tiene guardar el significado en `COMMENT` en lugar de solo en un documento aparte?** Vive con el objeto: se consulta con el mismo SQL que la estructura, viaja con los respaldos y las migraciones de la base y no se desincroniza fácilmente de ella. Un documento aparte puede perderse o quedar desactualizado cuando cambia la tabla.

2. **¿Quedaron registrados los COMMENT en la bitácora? ¿Con qué nivel de `log_statement`?** Sí, con `log_statement = 'mod'` (que incluye las sentencias de definición). En `E5-bitacora-postgresql-2026-12-04_070147.log` hay 13 líneas `statement: COMMENT`: 11 de `clientes` (líneas 19 a 29, 2026-12-04 06:50:53 a 06:54:01 UTC), una de `gobierno.solicitudes_cambio` (línea 45) y una de `canal_alta` (línea 53). La captura [Comment_bitacora](../img/Actividad3/Comment_bitacora.png) lo muestra.

3. **¿Qué información del diccionario debe mantenerse fuera del motor? ¿Por qué?** La que es organizativa y no estructural y debe estar bajo control de su propietario: quién aprueba accesos y correcciones, la base legal o el aviso de privacidad, los plazos de conservación y su fundamento jurídico, la clasificación aprobada y el historial de decisiones. Quien administra el motor puede cambiar un `COMMENT`, así que esa información debe tener también una copia versionada fuera de él (por ejemplo, este repositorio).