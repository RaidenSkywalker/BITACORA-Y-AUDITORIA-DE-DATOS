# Evidencia 01: Calidad de datos desde la operación

**Estudiante:** Zamora Serrano Irvin Donovan (grupo 4-3)<br>
**Actividad:** 1, Calidad de datos desde la operación<br>
**Servidor:** `dba-u3-pg` (PostgreSQL 16.15), base `comercial`<br>
**Script:** `sql/01-verificaciones-calidad.sql`

## Simulación de los dos registros con errores
Se insertaron dos registros capturados con errores (ids 7 y 8, 2026-12-04 06:37:29 UTC):
```sql
INSERT INTO clientes (nombre, correo, telefono, rfc, edad, ciudad, codigo_postal) VALUES
('Ana Lopez', 'ANA.LOPEZ@example.test', '6671234567', 'LOAA850315AB', 41, 'Culiacan', '80000'),
('Jorge Díaz', 'sin-correo', '667', NULL, -3, 'Culiacán', '8000');
```
Los dos INSERT quedaron en la auditoría de datos (`auditoria.cambios_clientes`, eventos 9 y 10, `evidencias/E4-muestra-auditoria.txt`) y la sentencia está en la bitácora (`E5-bitacora-postgresql-2026-12-04_070147.log`, línea 14). **No se eliminaron**: forman parte de los hallazgos del expediente.

Capturas: [insert](../img/Actividad1/insert.png).

## Verificaciones ejecutadas y resultados
| Verificación | Resultado |
|---|---|
| Posibles duplicados por correo (`lower(correo)`) | `ana.lopez@example.test`: 2 registros, ids **1, 7** |
| RFC con formato no válido o ausente | id **7** (`LOAA850315AB`, 12 caracteres) e id **8** (nulo) |
| Correo con formato no válido | id **8** (`sin-correo`) |
| Edad fuera de rango (menor de 18 o mayor de 120) | id **8** (`-3`) |
| Completitud | `total = 7`, `sin_telefono = 0`, `sin_rfc = 1` |
| Extra: teléfono o código postal con longitud incorrecta | id **8** (`telefono = 667`, `codigo_postal = 8000`) |

Capturas: [Posible_duplicados](../img/Actividad1/Posible_duplicados.png), [Rfc_invalido](../img/Actividad1/Rfc_invalido.png), [Correo_invalido](../img/Actividad1/Correo_invalido.png), [Edad_fuera_rango](../img/Actividad1/Edad_fuera_rango.png), [Completitud](../img/Actividad1/Completitud.png), [Telefono_CP](../img/Actividad1/Telefono_CP.png).

**Notas.** La expresión regular del RFC es una verificación de formato para la práctica: no valida que el RFC exista ni sustituye las reglas oficiales del SAT. Los identificadores dependen de lo insertado y eliminado en los laboratorios anteriores (el id 6 fue Pedro Ruiz, eliminado en el LAB-01). La consulta de duplicados de la guía trae `HAV ING` con un espacio, que produjo un error de sintaxis (`E5-...070147.log`, líneas 17 y 18); se corrigió a `HAVING`.

## Registro de hallazgos
| # | Hallazgo | Registros | Regla de calidad | ¿Quién decide la corrección? | Acción propuesta |
|---|---|---|---|---|---|
| C1 | Posible cliente duplicado | 1, 7 | Unicidad del correo | Gerencia Comercial (propietaria) | Confirmar si es la misma persona; si lo es, fusionar o eliminar el duplicado con solicitud de cambio |
| C2 | RFC incompleto (12 caracteres) | 7 | Formato del RFC | Gerencia Comercial | Obtener el RFC correcto del cliente y corregirlo con folio de cambio |
| C3 | RFC ausente | 8 | Completitud del RFC (necesario para facturar) | Gerencia Comercial | Solicitar el RFC al cliente o marcarlo como "no facturable" |
| C4 | Correo con formato no válido | 8 | Formato del correo | Gerencia Comercial | Contactar al cliente para obtener un correo válido |
| C5 | Edad fuera de rango (`-3`) | 8 | Rango 18 a 120 años | Gerencia Comercial | Corregir o dejar nulo según la fuente de captura |
| C6 | Teléfono incompleto (`667`) | 8 | Teléfono de 10 dígitos | Gerencia Comercial | Obtener el teléfono completo |
| C7 | Código postal incompleto (`8000`) | 8 | Código postal de 5 dígitos | Gerencia Comercial | Obtener el código postal correcto |

El DBA **detecta y escala**, no decide el valor correcto.

## Preguntas
1. **¿Por qué el DBA no debe corregir por su cuenta el RFC del registro 7?** Porque es custodio y no propietario del dato: no sabe cuál es el RFC correcto del cliente y no le corresponde decidirlo. Un RFC lo usa la facturación, así que una corrección sin respaldo puede generar comprobantes erróneos, y sería además un cambio no autorizado que incumple POL-06. Lo correcto es escalarlo a Gerencia Comercial y corregirlo con una solicitud de cambio aprobada.

2. **¿Qué restricción habría evitado cada hallazgo? ¿Quién debe aprobarla?**

| Hallazgo | Restricción que lo habría evitado |
|---|---|
| C1 | Índice `UNIQUE` sobre `lower(correo)` (si Gerencia Comercial decide que un correo identifica a un solo cliente) |
| C2 | `CHECK` con la expresión regular del formato del RFC |
| C3 | `NOT NULL` sobre `rfc`, o una regla de negocio que permita clientes sin RFC |
| C4 | `CHECK` con el formato del correo |
| C5 | `CHECK (edad BETWEEN 18 AND 120)` |
| C6 | `CHECK` de 10 dígitos en `telefono` |
| C7 | `CHECK` de 5 dígitos en `codigo_postal` |

   Las reglas las decide el propietario (Gerencia Comercial), el Comité de cambios aprueba el cambio con un folio en `gobierno.solicitudes_cambio` y el DBA lo implementa. Antes de agregar las restricciones hay que corregir los registros existentes o crearlas con `NOT VALID`.
   
3. **Si el DBA corrige un dato, ¿qué mecanismo del LAB-01 (Parte B) deja evidencia?** El disparador `trg_auditoria_clientes` (`tgenabled = O`, `evidencias/E3-disparadores.txt`) escribe en `auditoria.cambios_clientes` el valor anterior y el nuevo, el usuario, la aplicación, la IP y el momento. Además, la sentencia queda en la bitácora con `log_statement = 'mod'`.
