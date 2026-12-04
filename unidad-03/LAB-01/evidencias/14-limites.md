# Evidencia 14: Límites, lecturas y volumen

**Estudiante:** Zamora Serrano Irvin Donovan (grupo 4-3)
**Actividad:** 15, Límites: lecturas y volumen

## Comandos ejecutados
Lectura de datos sensibles por `soporte_ana` (sesión por red):
```powershell
docker exec -it dba-u3-pg psql "postgresql://soporte_ana:<REDACTED>@127.0.0.1/comercial" -c "SELECT nombre, rfc, telefono FROM clientes WHERE id = 3"
```
Cambio masivo (administrador):
```sql
UPDATE clientes SET segmento = 'regular';
```
Resultado: `UPDATE 5`.

## Comparación de fuentes
| Fuente | Resultado |
|---|---|
| Bitácora, sentencia `UPDATE clientes SET segmento` | **1 línea** (línea 162, 08:21:20 UTC) |
| Auditoría, operación UPDATE | **5 filas nuevas** (eventos 4 a 8, todas con `momento` 08:21:20.710598) |
| Total por operación en la auditoría | `DELETE` 1, `INSERT` 1, `UPDATE` 6 (1 del incidente + 5 del cambio masivo) |
| Bitácora, lectura del RFC por `soporte_ana` | **0 sentencias** |

La sesión de `soporte_ana` aparece en la bitácora solo con su conexión y desconexión (PID 741, 08:20:34 UTC); la sentencia `SELECT` no quedó registrada.

**Nota sobre un falso positivo:** la consulta de la guía (`LIKE '%user=soporte_ana%SELECT nombre, rfc%'`) devolvió `1`. Esa línea no era una lectura de `soporte_ana`: era la continuación de mi propia consulta, que había fallado por un error de sintaxis al pegarla junto con el prompt (`ERROR: syntax error at or near "comercial"`, líneas 165 a 167 de la bitácora). Como un error registra la sentencia completa, el patrón de búsqueda se encontró a sí mismo. Anclando la búsqueda a líneas con formato de registro (`'^20.*user=soporte_ana.*statement: SELECT nombre, rfc'`) el resultado correcto es `0`.

Capturas: [consulta-ps](../img/Parte%20B/Actividad15/consulta-ps.png), [update_admin](../img/Parte%20B/Actividad15/update_admin.png), [consulta-bitacora1](../img/Parte%20B/Actividad15/consulta-bitacora1.png), [consulta-bitacora2](../img/Parte%20B/Actividad15/consulta-bitacora2.png), [veri](../img/Parte%20B/Actividad15/veri.png), [veri2](../img/Parte%20B/Actividad15/veri2.png).

## Alternativas para registrar lecturas
| Alternativa | Ventaja | Desventaja |
|---|---|---|
| `log_statement = 'all'` | No requiere instalar nada | Registra todas las consultas de todas las tablas |
| Entregar el dato solo mediante una función que registre su uso | Control preciso | Requiere cambiar la aplicación |
| `pgaudit` con auditoría de objeto (Parte C) | Registra lecturas por tabla y por columna | Requiere instalar una extensión |

## Preguntas
1. **Si `clientes` tuviera un millón de registros, ¿qué ocurriría con la auditoría tras un UPDATE sin WHERE?** Se generaría un millón de filas en `auditoria.cambios_clientes`, cada una con el registro completo en JSON antes y después. Crecería el almacenamiento, la sentencia tardaría más (el disparador corre fila por fila) y consultar la auditoría sería más costoso, mientras la bitácora seguiría mostrando una sola línea.
2. **¿Quién podría autorizar la depuración de `auditoria.cambios_clientes`?** No el DBA por sí solo. Debe autorizarlo quien tenga la responsabilidad sobre el dato y la evidencia (responsable de seguridad de la información, cumplimiento o el dueño del dato), según la política de retención y dejando registro de la autorización.
3. **¿Por qué `log_statement = 'all'` puede convertir la bitácora en un nuevo depósito de datos sensibles?** Cada sentencia se guarda con sus valores literales (RFC, teléfonos, correos en `WHERE` e `INSERT`, resultados filtrados por texto). La bitácora acumula así una copia de datos sensibles sin la clasificación ni los controles de la tabla original, igual que la contraseña que quedó visible en la Actividad 6.
