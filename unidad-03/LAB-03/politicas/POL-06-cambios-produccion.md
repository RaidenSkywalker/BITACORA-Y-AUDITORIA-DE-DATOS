# POL-06 — Cambios en producción

**Estudiante:** Zamora Serrano Irvin Donovan<br> . **grupo 4-3**<br> · **Versión:** 1.0<br> · **Fecha:** 30-11-2026<br>

**Objetivo:** reducir el riesgo de cambios no autorizados o fuera de ventana en la base de producción, y poder demostrar después que cada cambio estaba aprobado.

**Alcance:** cambios de estructura, privilegios, configuración del registro y datos masivos en las bases `comercial` de PostgreSQL y MongoDB.

**Definición de ambiente (Unidad I):** conjunto aislado de infraestructura, datos y accesos con un propósito propio. Los ambientes de la base son `desarrollo`, `pruebas` y `produccion` (los valores que acepta `gobierno.solicitudes_cambio.ambiente`); producción es donde residen los datos reales de los clientes. *(Sustituir por la definición textual de la Unidad I si el apunte la redacta distinto.)*

**Regla:**
1. **Antes:** todo cambio en producción tiene una solicitud con folio en `gobierno.solicitudes_cambio`, con `solicitado_por`, `aprobado_por`, `fecha_aprobacion` y una ventana (`ventana_inicio`, `ventana_fin`); sin aprobación no se ejecuta.
2. **Durante:** el DBA ejecuta el cambio solo dentro de la ventana, con el disparador `trg_auditoria_clientes` y el registro (`log_statement = mod`) habilitados. Desactivar el disparador o bajar el nivel de registro requiere folio y aprobación de Seguridad.
3. **Después:** el DBA anota la ejecución y, cada mes, una persona **distinta** concilia la bitácora de cambios de estructura y privilegios con los folios. Las diferencias se registran como hallazgos y no se corrigen en silencio.

**Responsable:** aprueba el Comité de cambios; ejecuta el DBA; concilia Seguridad de la información o Auditoría interna.

**Excepciones:** un cambio de emergencia para contener una falla en producción, autorizado por Seguridad y regularizado con folio en un día hábil.

**Evidencia:**
- `gobierno.solicitudes_cambio` (folio CAM-2026-014, aprobado por el Comité de cambios).
- Bitácora E5 `070147`, línea 52: `ALTER TABLE clientes ADD COLUMN ... canal_alta` (2026-12-04 07:50:12 UTC) y `dentro_de_ventana = t` (captura `Actividad7/verificacion_ventana.png`).
- `evidencias/06-conciliacion.md` (conciliación de 21 sentencias: 1 autorizada y 20 sin folio, con 4 hallazgos con efecto).
- Hoy **no existe** un acta de revisión mensual; la conciliación se hizo una vez, como práctica.

**Revisión:** trimestral.

**Relación con otras políticas:** POL-01 (los accesos también usan folio), POL-04 (la restauración es un cambio) y POL-03 (la conciliación necesita las bitácoras conservadas).
