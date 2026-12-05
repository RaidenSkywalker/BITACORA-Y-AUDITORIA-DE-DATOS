# POL-02 — Respaldo

**Estudiante:** Zamora Serrano Irvin Donovan<br>
**grupo 4-3**<br>
**Versión:** 1.0<br>
**Fecha:** 29-11-2026

**Objetivo:** reducir el riesgo de perder datos de clientes, la auditoría o la evidencia, y de descubrir que un respaldo no sirve hasta que ya se necesita.

**Alcance:** base `comercial` de PostgreSQL (esquemas `public`, `auditoria` y `gobierno`) y de MongoDB (`comercial` y `auditoria`), y las bitácoras exportadas con sus hashes.

**Regla:**
1. Se respalda diariamente toda la información del alcance (la pérdida máxima aceptable la fija el propietario del dato; se propone 24 horas), y los respaldos se conservan según POL-03.
2. Al menos una vez al mes se restaura un respaldo en el ambiente de pruebas, y lo verifica una persona **distinta** del DBA que lo generó.
3. Los respaldos se guardan fuera del servidor que respaldan.

El procedimiento técnico se definirá en la Unidad V.

**Responsable:** decide el propietario del dato; ejecuta el DBA; verifica Seguridad de la información.

**Excepciones:** pausar un respaldo por mantenimiento hasta 48 horas, autorizado por el propietario y con folio en `gobierno.solicitudes_cambio`.

**Evidencia:** hoy **no existe** un registro de respaldos ni de verificaciones de restauración (no se ha practicado; es tema de la Unidad V). Cuando exista, debe incluir el acta de cada verificación mensual. Para las bitácoras exportadas, los hashes de `E5-bitacora-postgresql.sha256` y `E6-mongodb/hashes.sha256` muestran el control de integridad que se aplicará.

**Revisión:** semestral.

**Relación con otras políticas:** POL-03 (cuánto se conserva), POL-04 (cuándo se restaura) y POL-06 (un cambio en el esquema de respaldo requiere folio).
