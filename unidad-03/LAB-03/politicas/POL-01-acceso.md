# POL-01 — Acceso

**Estudiante:** Zamora Serrano Irvin Donovan<br> 
**grupo 4-3**<br>  
**Versión:** 1.0<br>
**Fecha:** 2026-12-04

**Objetivo:** reducir el riesgo de que alguien acceda a datos de clientes, a la auditoría o a las bitácoras sin necesidad ni autorización, o conserve privilegios que ya no necesita.

**Alcance:** bases `comercial` de PostgreSQL (esquemas `public`, `auditoria`, `dba` y `gobierno`) y de MongoDB (`comercial` y `auditoria`), en el ambiente de producción y en cualquier ambiente que use datos reales.

**Regla:**
1. Todo acceso nuevo o ampliado se solicita por escrito, lo aprueba el propietario del dato (Gerencia Comercial para `clientes`; Seguridad de la información para auditoría y bitácoras) y se registra con folio en `gobierno.solicitudes_cambio` **antes** de que el DBA otorgue el privilegio.
2. Cada rol recibe el privilegio mínimo: soporte accede a datos personales solo por la vista enmascarada, y las aplicaciones no tienen acceso a `auditoria` ni a `dba`.
3. Cada trimestre el DBA compara los privilegios vigentes (consulta de `E2-privilegios.txt`) con los folios aprobados, y Seguridad revisa el resultado y revoca lo que no tenga folio.

**Responsable:** decide el propietario del dato; ejecuta el DBA; revisa Seguridad de la información (no el DBA que otorga los privilegios).

**Excepciones:** un acceso de emergencia por hasta 24 horas, autorizado por Seguridad de la información, con folio regularizado en dos días hábiles.

**Evidencia:**
- `LAB-03/evidencias/E2-privilegios.txt` (privilegios vigentes) y E5 (`LAB-03/evidencias/E5-bitacora-postgresql-2026-11-29_051038.log`, líneas 31 y 32: `REVOKE`/`GRANT` registrados con usuario y hora).
- `gobierno.solicitudes_cambio` (folios aprobados).
- Hoy **no existe** una tabla de solicitudes de acceso (CAM-2026-014 es un cambio de estructura) ni actas de revisión trimestral.

**Revisión:** trimestral (la política, anual).

**Relación con otras políticas:** POL-06 (los folios), POL-05 (acceso a datos sensibles) y POL-03 (conservación de la evidencia de accesos).
