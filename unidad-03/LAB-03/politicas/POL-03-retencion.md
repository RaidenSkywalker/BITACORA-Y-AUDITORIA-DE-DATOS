# POL-03 — Retención

**Estudiante:** Zamora Serrano Irvin Donovan<br>
**grupo 4-3**<br>
**Versión:** 1.0<br> 
**Fecha:** 29-11-2026

**Objetivo:** reducir el riesgo de borrar evidencia antes de que sirva para una revisión, y el de conservar datos personales más tiempo del necesario.

**Alcance:** datos de clientes (PostgreSQL y MongoDB), auditoría de datos, bitácoras de PostgreSQL y mongod, `system.profile`, instantáneas de privilegios y respaldos.

**Regla:**
1. Las bitácoras de accesos, de modificaciones de datos, de mongod y las exportaciones de `system.profile` se conservan **12 meses**; los cambios de privilegios y de estructura, `auditoria.cambios_clientes` y las instantáneas de privilegios, **24 meses** (detalle en `evidencias/05-conservacion.md`).
2. El periodo de conservación de los datos de clientes y los plazos legales de la evidencia son **plazo a confirmar con el área jurídica** (obligaciones fiscales sobre comprobantes de facturación y normativa de protección de datos personales aplicable).
3. Al vencer el plazo, ningún registro se destruye sin acta autorizada por Seguridad de la información, y nunca mientras esté bajo investigación o requerimiento.
4. Todo archivo de bitácora exportado lleva un hash SHA-256 custodiado por Seguridad.

**Responsable:** decide Seguridad de la información (con jurídico y el propietario del dato); ejecuta el DBA.

**Excepciones:** conservar un registro más tiempo por una investigación abierta, autorizado por Seguridad. Acortar un plazo requiere además a jurídico.

**Evidencia:**
- `evidencias/05-conservacion.md` (criterio por tipo de registro).
- `E5-bitacora-postgresql.sha256` y `E6-mongodb/hashes.sha256` (hashes de las bitácoras exportadas).
- La columna `fecha_alta` de `clientes` (según su comentario, sirve para calcular el periodo de retención).
- Hoy **no existe** un acta de destrucción ni de depuración.

**Coherencia con POL-05:** los 24 meses de la auditoría cubren el tiempo que POL-05 necesita para investigar un acceso indebido a datos sensibles; no se permite depurar antes.

**Revisión:** anual.

**Relación con otras políticas:** POL-02 (respaldos) y POL-05 (investigación de accesos).
