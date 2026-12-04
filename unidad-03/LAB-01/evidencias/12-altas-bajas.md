# Evidencia 12: Altas y bajas

**Estudiante:** Zamora Serrano Irvin Donovan (grupo 4-3)
**Actividad:** 13, Altas y bajas

## Comandos ejecutados (administrador)
```sql
INSERT INTO clientes (nombre, correo, rfc, edad, ciudad, codigo_postal)
VALUES ('Pedro Ruiz', 'pedro.ruiz@example.test', 'RUPE950101AAA', 30, 'Guasave', '81000');
DELETE FROM clientes WHERE nombre = 'Pedro Ruiz';

SELECT id_evento, usuario_sesion, aplicacion, ip_cliente, operacion, id_cliente,
       valores_antes ->> 'rfc' AS rfc_antes, valores_despues ->> 'rfc' AS rfc_despues
FROM auditoria.cambios_clientes ORDER BY id_evento;
```
Resultado:
```
 id_evento | usuario_sesion |   aplicacion   | ip_cliente | operacion | id_cliente |   rfc_antes   |  rfc_despues
-----------+----------------+----------------+------------+-----------+------------+---------------+---------------
         1 | app_ventas     | app-ventas-web | 127.0.0.1  | UPDATE    |          3 | GAMA780912XYZ | GAMA780912ZZZ
         2 | postgres       | psql           |            | INSERT    |          6 |               | RUPE950101AAA
         3 | postgres       | psql           |            | DELETE    |          6 | RUPE950101AAA |
```
En un INSERT solo hay valor "después" y en un DELETE solo valor "antes", tal como programé la función. Las sentencias también aparecen en la bitácora (líneas 138 y 140, 07:52:15 y 07:52:32 UTC).

Capturas: [alta-baja_cliente](../img/Parte%20B/Actividad13/alta-baja_cliente.png), [consulta-bitacora](../img/Parte%20B/Actividad13/consulta-bitacora.png).

## Preguntas
1. **Pedro Ruiz ya no existe en `clientes`. ¿Dónde queda evidencia de que existió y de sus datos?** En `auditoria.cambios_clientes` (eventos 2 y 3, con el registro completo en `valores_antes` del DELETE) y, de forma parcial, en la bitácora como texto de las sentencias.
2. **¿Por qué `ip_cliente` está vacía en los eventos 2 y 3?** Porque me conecté por el socket local del servidor (`docker exec ... psql -U postgres`), sin dirección IP; en la bitácora aparece como `client=[local]`.
3. **Conflicto con la política de retención de la Unidad II.** La política pide eliminar datos cuando ya no son necesarios, pero los datos personales de Pedro Ruiz siguen en la auditoría. Chocan dos intereses: eliminar lo que ya no se necesita y conservar evidencia para auditorías e investigaciones. No lo resuelve el DBA por su cuenta: debe definirlo la política de retención, con quien sea responsable del dato (dueño del dato, cumplimiento o área legal), y quedar documentado.
