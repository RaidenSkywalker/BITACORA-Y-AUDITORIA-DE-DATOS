# Evidencia 07: Modificaciones de datos, `ddl` frente a `mod`

**Estudiante:** Zamora Serrano Irvin Donovan (grupo 4-3)
**Actividad:** 7, Modificaciones de datos

## Parte 1: nivel `ddl`
```powershell
docker exec -it dba-u3-pg psql "postgresql://app_ventas:<REDACTED>@127.0.0.1/comercial?application_name=app-ventas-web" -c "UPDATE clientes SET rfc = 'GAMA780912XYZ' WHERE id = 3"
```
Resultado: `UPDATE 1`. En la bitácora (líneas 38 a 41) aparecen la conexión autenticada, la autorizada y la desconexión de `app_ventas` (06:33:37 UTC), **pero no el UPDATE**. Con `ddl` las modificaciones de datos no se registran.

## Parte 2: cambio a `mod`
```sql
ALTER SYSTEM SET log_statement = 'mod';
SELECT pg_reload_conf();
```
```powershell
docker exec -it dba-u3-pg psql "postgresql://app_ventas:<REDACTED>@127.0.0.1/comercial?application_name=app-ventas-web" -c "UPDATE clientes SET telefono = '6679990000' WHERE id = 3" -c "SELECT nombre, rfc FROM clientes WHERE id = 3"
```
Líneas relevantes de `bitacora-lab01.log`:
```
2026-11-29 06:35:43.709 UTC [184] user=postgres db=comercial app=psql client=[local] LOG:  statement: ALTER SYSTEM SET log_statement = 'mod';
2026-11-29 06:35:58.175 UTC [1] user= db= app= client= LOG:  parameter "log_statement" changed to "mod"
2026-11-29 06:38:07.079 UTC [385] user=app_ventas db=comercial app=app-ventas-web client=127.0.0.1 LOG:  statement: UPDATE clientes SET telefono = '6679990000' WHERE id = 3
```
Capturas: [Upadte-rfc](../img/Parte%20A/Actividad7/Upadte-rfc.png), [consulta-cambio](../img/Parte%20A/Actividad7/consulta-cambio.png), [cambio-nivel](../img/Parte%20A/Actividad7/cambio-nivel.png), [modificacion-lectura](../img/Parte%20A/Actividad7/modificacion-lectura.png), [verificacion-cambios](../img/Parte%20A/Actividad7/verificacion-cambios.png).

## Análisis
- Con `mod` aparecen quién (`app_ventas`), cuándo (06:38:07 UTC), desde dónde (127.0.0.1), con qué aplicación (`app-ventas-web`) y qué sentencia.
- El `SELECT nombre, rfc ...` que leyó el RFC **no aparece**: con `mod` las lecturas no se registran.
- La bitácora muestra lo que se escribió, pero no el valor anterior del teléfono.
- Esta vez el `ALTER SYSTEM` sí quedó registrado, porque `log_statement` ya valía `ddl` cuando lo ejecuté (a diferencia de la Actividad 4).

## Preguntas
1. **¿Qué nivel habría registrado la lectura del RFC y qué costo tendría?** Solo `all`. En un servidor con miles de consultas por minuto, la bitácora crecería enormemente (almacenamiento, rotación, dificultad para encontrar algo) y además guardaría datos sensibles dentro de las sentencias.
2. **¿Qué le falta a esta bitácora para revertir el cambio con certeza?** El valor anterior. Sé que el teléfono quedó en `6679990000`, pero no a qué valor debería volver. Eso se resuelve en la Parte B con la tabla de auditoría y el disparador.
