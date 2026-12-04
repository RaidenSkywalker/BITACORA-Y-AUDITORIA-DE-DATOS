# Evidencia 03: El incidente sin bitácora

**Estudiante:** Zamora Serrano Irvin Donovan (grupo 4-3)
**Actividad:** 3, El incidente sin bitácora

## Comando ejecutado (sesión por red, aplicación de ventas)
```powershell
docker exec -it dba-u3-pg psql "postgresql://app_ventas:<REDACTED>@127.0.0.1/comercial?application_name=app-ventas-web" -c "UPDATE clientes SET rfc = 'GAMA780912XXX' WHERE id = 3"
```
Resultado: `UPDATE 1`

## Búsqueda de evidencia (sesión de administrador)
```sql
SELECT linea FROM dba.bitacora
WHERE linea ILIKE '%update%' OR linea LIKE '%app_ventas%';
```
Resultado: `(0 rows)`. No aparece el UPDATE ni la conexión de `app_ventas`.

Capturas: [1-1](../img/Parte%20A/Actividad3/1-1.png), [1-2](../img/Parte%20A/Actividad3/1-2.png), [1-3](../img/Parte%20A/Actividad3/1-3.png).

## Interpretación
1. **¿Puedo demostrar quién modificó el RFC?** No. Sin `log_connections` ni `log_statement` no hay línea con usuario, hora, IP ni sentencia. Sé que lo hice yo porque ejecuté el comando, pero el servidor no puede demostrarlo.
2. **¿Puedo demostrar que no lo hizo `soporte_ana`?** Tampoco. Por privilegios `soporte_ana` solo tenía `SELECT`, pero un privilegio es una regla de lo que se puede hacer, no un registro de lo que se hizo. Tampoco se puede descartar al administrador.
3. **¿Los privilegios de la Unidad II impidieron el cambio? ¿Debían impedirlo?** No lo impidieron, porque `app_ventas` tiene `UPDATE` sobre `clientes`. Tampoco debían impedirlo: la aplicación necesita actualizar clientes para funcionar. Los privilegios responden *quién puede hacerlo*, no *quién lo hizo*.
4. **¿Qué tendría que haber estado configurado antes?** `log_connections`, `log_disconnections`, un `log_line_prefix` con usuario, base, aplicación y cliente, y un `log_statement` que cubra las modificaciones (`mod`), más el colector de bitácora.

**Idea central:** la auditoría no puede configurarse después para eventos que ya ocurrieron. Lo que no se registró en su momento no puede reconstruirse.
