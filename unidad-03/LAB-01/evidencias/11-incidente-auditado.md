# Evidencia 11: El incidente auditado (Actividades 11 y 12)

**Estudiante:** Zamora Serrano Irvin Donovan (grupo 4-3)
**Actividades:** 11, Crear la función y el disparador · 12, El incidente auditado

## Actividad 11: función y disparador
Se creó `auditoria.registrar_cambio_cliente()` (`SECURITY DEFINER`, `SET search_path = pg_catalog, public`), se le quitó el acceso a PUBLIC y se creó el disparador `trg_auditoria_clientes` (`AFTER INSERT OR UPDATE OR DELETE ... FOR EACH ROW`). Código completo en `sql/05-funcion-disparador.sql`.
```sql
SELECT tgname, tgenabled, tgrelid::regclass FROM pg_trigger WHERE NOT tgisinternal;
```
Resultado: `trg_auditoria_clientes | O | clientes` (`O` = habilitado).

Capturas: [create-funcion](../img/Parte%20B/Actividad11/create-funcion.png), [create-trigger](../img/Parte%20B/Actividad11/create-trigger.png), [verificar-trigger](../img/Parte%20B/Actividad11/verificar-trigger.png), [verificar-bitacora](../img/Parte%20B/Actividad11/verificar-bitacora.png).

### Preguntas de la Actividad 11
1. **¿Por qué `REVOKE ALL ON FUNCTION ... FROM PUBLIC` si el disparador seguirá funcionando para `app_ventas`?** Por defecto cualquier rol puede ejecutar una función nueva. Quitar ese permiso evita que alguien la invoque manualmente. El disparador no se ve afectado porque el privilegio de ejecución se comprueba cuando se crea el disparador, no cada vez que se dispara.
2. **Hipótesis: ¿qué pasaría si la función no fuera `SECURITY DEFINER`?** El `INSERT` dentro de la función correría con los privilegios de `app_ventas`, que no tiene acceso al esquema `auditoria`. El disparador fallaría con `permission denied for schema auditoria` y, como el disparador forma parte de la misma operación, el `UPDATE` sobre `clientes` también fallaría: la aplicación dejaría de poder modificar clientes.
3. **¿Quedó registrada en `dba.bitacora` la creación del esquema, la tabla, la función y el disparador?** Sí. Con `log_statement = 'mod'` se registran también las sentencias de definición (`ddl`). En `bitacora-lab01.log` aparecen `CREATE SCHEMA auditoria`, `REVOKE ALL ON SCHEMA auditoria`, `CREATE TABLE auditoria.cambios_clientes`, `CREATE OR REPLACE FUNCTION auditoria.registrar_cambio_cliente()`, `REVOKE ALL ON FUNCTION ...` y `CREATE TRIGGER trg_auditoria_clientes`, todas con `user=postgres`.

## Actividad 12: incidente auditado
Cambio como aplicación de ventas y verificación de acceso:
```powershell
docker exec -it dba-u3-pg psql "postgresql://app_ventas:<REDACTED>@127.0.0.1/comercial?application_name=app-ventas-web" -c "UPDATE clientes SET rfc = 'GAMA780912ZZZ' WHERE id = 3"
docker exec -it dba-u3-pg psql "postgresql://app_ventas:<REDACTED>@127.0.0.1/comercial" -c "SELECT * FROM auditoria.cambios_clientes"
```
Resultados: `UPDATE 1` y `ERROR: permission denied for schema auditoria` (la aplicación puede provocar que se escriba en la auditoría, pero no puede leerla).

Consulta del administrador (registro 1 de la auditoría):
```
 id_evento        | 1
 momento          | 2026-11-29 07:37:41.997632+00
 usuario_sesion   | app_ventas
 usuario_efectivo | postgres
 aplicacion       | app-ventas-web
 ip_cliente       | 127.0.0.1
 operacion        | UPDATE
 id_cliente       | 3
```
Campo modificado (consulta en `sql/06-campos-modificados.sql`):
```
 id_evento | usuario_sesion | ip_cliente | campo |     antes     |    despues
-----------+----------------+------------+-------+---------------+---------------
         1 | app_ventas     | 127.0.0.1  | rfc   | GAMA780912XYZ | GAMA780912ZZZ
```
La línea 128 de la bitácora (`statement: UPDATE clientes SET rfc = 'GAMA780912ZZZ' WHERE id = 3`) coincide con el `momento` del evento 1 (07:37:41.997 UTC): dos fuentes independientes registran el mismo cambio.

Capturas: [cambios-ps](../img/Parte%20B/Actividad12/cambios-ps.png), [consulta-c_clientes](../img/Parte%20B/Actividad12/consulta-c_clientes.png), [verificar-cambios](../img/Parte%20B/Actividad12/verificar-cambios.png).

### Preguntas de la Actividad 12
1. **Comparar con la hipótesis.** Se confirma el papel de `SECURITY DEFINER`: `app_ventas` no puede leer ni escribir en `auditoria` (error de permisos), pero la función, ejecutándose con los privilegios de su dueño, sí escribe. Eso también explica `usuario_efectivo = postgres`: dentro de la función `current_user` es el propietario.
2. **`UPDATE` que restauraría el valor anterior** (solo documentada, **no ejecutada** para no alterar los conteos de la auditoría):
```sql
UPDATE clientes SET rfc = 'GAMA780912XYZ' WHERE id = 3;
```
3. **¿`aplicacion` o `ip_cliente`?** Para una investigación vale más `ip_cliente`: la obtiene el servidor de la conexión misma. `application_name` lo declara el propio cliente en la cadena de conexión y lo puede escribir como quiera, así que distingue aplicaciones legítimas pero no es evidencia fuerte de identidad. Además, `usuario_sesion` solo identifica el rol, no a la persona, si varios comparten `app_ventas`.
