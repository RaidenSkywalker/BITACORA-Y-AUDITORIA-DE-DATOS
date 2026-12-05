# Evidencia 02: Propietarios, custodios y usuarios

**Estudiante:** Zamora Serrano Irvin Donovan (grupo 4-3)<br>
**Actividad:** 2, Propietarios, custodios y usuarios<br>

> **Nota.** Esta matriz amplía la de la Unidad II con las figuras de la sección 4.2 y con los objetos creados en esta unidad. Los nombres de propietario y de las áreas que aprueban son una **propuesta** para la empresa ficticia Comercializadora Norte; deben ajustarse a la matriz de gobierno de datos de la Unidad II.

| Conjunto de datos | Propietario | Custodio | Usuarios autorizados | Quién aprueba accesos | Quién aprueba correcciones |
|---|---|---|---|---|---|
| `comercial.public.clientes` (PostgreSQL) | Gerencia Comercial | DBA | `app_ventas` (SELECT, UPDATE); `soporte_ana` (SELECT) | Gerencia Comercial, con visto bueno de Seguridad de la información | Gerencia Comercial; el DBA ejecuta con folio de cambio |
| `auditoria.cambios_clientes` (PostgreSQL) | Seguridad de la información (con Auditoría interna como usuaria) | DBA | Auditoría interna y Seguridad (lectura); el DBA solo lee; las aplicaciones, ningún acceso | Seguridad de la información | No se corrige. La depuración la autoriza Seguridad con jurídico, según POL-03 |
| Bitácora de PostgreSQL (archivos del colector y vista `dba.bitacora`) | Seguridad de la información | DBA (ver nota) | Seguridad de la información y Auditoría interna (lectura) | Seguridad de la información | No se corrige; solo se conserva o se destruye según POL-03 |
| `gobierno.solicitudes_cambio` (PostgreSQL) | Comité de cambios | DBA | Comité de cambios (alta y aprobación); DBA (consulta y registro de la ejecución) | Comité de cambios | Comité de cambios |
| `comercial.clientes` (MongoDB) | Gerencia de Comercio Electrónico (tienda) | DBA | `app_ventas` (`readWrite`) | Gerencia de Comercio Electrónico | Gerencia de Comercio Electrónico; el DBA ejecuta con folio |
| `comercial.system.profile` (MongoDB) | Seguridad de la información | DBA | `admin` (lectura) | Seguridad de la información | No se corrige; se exporta y se conserva según POL-03 |
| `auditoria.instantaneas_privilegios` (MongoDB) | Seguridad de la información | DBA (con la restricción de la POL-01) | Seguridad y Auditoría interna (lectura) | Seguridad de la información | No se corrige |

**Nota sobre la bitácora.** El custodio técnico de los archivos es el DBA, pero el DBA también es quien realiza las operaciones registradas. Para que el custodio no controle su propia evidencia, la POL-03 exige una copia exportada, con hash, bajo custodia de Seguridad de la información.

## Preguntas
1. **¿Por qué el propietario de `auditoria.cambios_clientes` no debería ser el mismo que opera `clientes`?** Porque esa tabla existe para demostrar lo que se hizo sobre `clientes`. Si la misma área decide los cambios sobre los clientes y también es dueña de la evidencia, puede alterarla o depurarla para ocultar sus propias acciones. Es el principio de separación de funciones: lo vimos en la Actividad 14 del LAB-01, donde el administrador pudo desactivar el disparador.

2. **¿Quién debería poder leer las bitácoras y la vista `dba.bitacora`?** Solo Seguridad de la información, Auditoría interna y el DBA, y con el menor privilegio posible. En el LAB-01 la bitácora contenía una contraseña en texto claro (`CREATE ROLE rol_temporal ... PASSWORD`, `E5-...051038.log`, línea 34 en el original) y datos personales dentro de las sentencias; por eso la vista `dba.bitacora` está en un esquema sin acceso para PUBLIC y `pg_read_file` está limitada a superusuarios.

3. **¿Qué ocurre con la responsabilidad sobre un dato cuando nadie la tiene asignada?** Nadie decide si un valor es correcto, quién puede acceder ni cuánto tiempo se conserva, y nadie responde por un cambio indebido. Es el problema inicial de la unidad: el RFC de María García apareció modificado y no había quién pudiera decir si el cambio era legítimo, un error o un abuso.
