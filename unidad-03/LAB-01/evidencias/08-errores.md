# Evidencia 08: Errores y operaciones rechazadas

**Estudiante:** Zamora Serrano Irvin Donovan (grupo 4-3)
**Actividad:** 8, Errores y operaciones rechazadas

## Comandos ejecutados
Sesión por red como `soporte_ana`:
```powershell
docker exec -it dba-u3-pg psql "postgresql://soporte_ana:<REDACTED>@127.0.0.1/comercial" -c "DELETE FROM clientes WHERE id = 5"
```
Resultado: `ERROR: permission denied for table clientes`.

Sesión de administrador:
```sql
DROP ROLE soporte_ana;
```
Resultado: `ERROR: role "soporte_ana" cannot be dropped because some objects depend on it` y `DETAIL: privileges for table clientes`.

Capturas: [Error](../img/Parte%20A/Actividad8/Error.png), [Error-db](../img/Parte%20A/Actividad8/Error-db.png), [bitacora](../img/Parte%20A/Actividad8/bitacora.png).

## Consulta a la bitácora
La consulta de la guía no devolvió filas, porque la bitácora real escribe **dos espacios** después de `ERROR:`, `STATEMENT:` y `DETAIL:`, y el patrón de la guía tenía uno. La versión corregida usa `+`:
```sql
SELECT linea FROM dba.bitacora
WHERE linea ~ '(ERROR|STATEMENT|DETAIL): +(permission|privileges|role|DELETE|DROP)'
ORDER BY num;
```
Líneas relevantes de `bitacora-lab01.log`:
```
2026-11-29 06:55:11.539 UTC [435] user=soporte_ana db=comercial app=psql client=127.0.0.1 LOG:  statement: DELETE FROM clientes WHERE id = 5
2026-11-29 06:55:11.541 UTC [435] user=soporte_ana db=comercial app=psql client=127.0.0.1 ERROR:  permission denied for table clientes
2026-11-29 06:55:11.541 UTC [435] user=soporte_ana db=comercial app=psql client=127.0.0.1 STATEMENT:  DELETE FROM clientes WHERE id = 5
2026-11-29 06:56:32.528 UTC [184] user=postgres db=comercial app=psql client=[local] ERROR:  role "soporte_ana" cannot be dropped because some objects depend on it
2026-11-29 06:56:32.528 UTC [184] user=postgres db=comercial app=psql client=[local] DETAIL:  privileges for table clientes
2026-11-29 06:56:32.528 UTC [184] user=postgres db=comercial app=psql client=[local] STATEMENT:  DROP ROLE soporte_ana;
```
Con `log_statement = 'mod'` aparece además `LOG: statement: DELETE ...` antes del error. La línea `STATEMENT:` que acompaña a cada `ERROR` la produce `log_min_error_statement = error`, independientemente de `log_statement`.

## Preguntas
1. **¿El intento de `soporte_ana` causó daño? ¿Por qué auditarlo de todos modos?** No se modificó nada. Pero un intento rechazado puede indicar un error, una cuenta comprometida o alguien explorando sus límites. Si solo se registra lo exitoso, se pierde esa señal temprana.
2. **Diferencia entre error de autorización y de autenticación.** La autenticación (Actividad 5, `FATAL: password authentication failed`) ocurre antes de que el servidor sepa quién es el usuario y termina la conexión. La autorización (`ERROR: permission denied`) ocurre con la sesión ya abierta e identificada, cuando el rol intenta una operación que no tiene permitida; la sesión sigue viva.
3. **¿Qué indica el error de `DROP ROLE` sobre el orden para dar de baja a un usuario?** Un rol no se puede eliminar mientras tenga privilegios u objetos. Primero hay que revocar sus privilegios (o reasignar/eliminar sus objetos) y solo después eliminarlo.
