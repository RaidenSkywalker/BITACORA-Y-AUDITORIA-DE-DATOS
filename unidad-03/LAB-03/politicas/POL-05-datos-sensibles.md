# POL-05 — Uso de datos sensibles

**Estudiante:** Zamora Serrano Irvin Donovan<br> . **grupo 4-3**<br> · **Versión:** 1.0<br> · **Fecha:** 30-11-2026<br>

**Objetivo:** reducir el riesgo de acceso indebido a datos personales y de que esos datos terminen copiados en bitácoras, exportaciones o documentos.

**Alcance:** las columnas de `clientes` clasificadas como dato personal en el diccionario (`nombre`, `correo`, `telefono`, `rfc`, `edad`, `ciudad`, `codigo_postal`), su copia en `auditoria.cambios_clientes`, las bitácoras y `system.profile`.

**Regla:**
1. Solo acceden a datos sensibles los roles autorizados por el propietario, con una justificación por escrito (POL-01). Soporte los consulta únicamente enmascarados.
2. Las lecturas de las columnas sensibles `rfc` y `telefono` se registran con auditoría de objeto (pgaudit con rol auditor) y, en MongoDB, con el perfilador a nivel 2 durante las revisiones; Seguridad revisa los registros cada mes.
3. Está prohibido escribir contraseñas o valores sensibles en sentencias (se usa `\password`); toda exportación sustituye los secretos por `<REDACTED>` antes de salir del servidor, y los expedientes no reproducen datos completos.

**Responsable:** decide el propietario del dato; ejecuta el DBA; revisa Seguridad de la información.

**Excepciones:** un acceso excepcional a datos completos para una investigación, autorizado por Seguridad con folio.

**Evidencia:**
- LAB-01 `evidencias/16-pgaudit.md`: líneas `AUDIT: OBJECT,...,READ` de las lecturas de `rfc` (servidor `dba-u3-pgaudit`).
- `E6-mongodb/system-profile-actividad3.json`: el `query` de `app_ventas` registrado por el perfilador.
- `E4-muestra-auditoria.txt` (solo metadatos) y `E5-bitacora-postgresql.sha256` (bitácora exportada sin secretos).
- Hoy pgaudit está activo **solo** en `dba-u3-pgaudit`, no en `dba-u3-pg`; y **no existen** actas de revisión mensual de lecturas.

**Revisión:** trimestral.

**Coherencia con POL-03:** la evidencia de estos accesos se conserva 24 meses, de modo que una investigación puede reconstruir quién leyó qué.

**Relación con otras políticas:** POL-01 (quién accede), POL-03 (conservación) y POL-06 (cambios en los controles).
