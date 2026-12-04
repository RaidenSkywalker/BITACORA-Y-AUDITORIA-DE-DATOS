# Evidencia 13: Intentos de manipular la auditoría

**Estudiante:** Zamora Serrano Irvin Donovan (grupo 4-3)
**Actividad:** 14, Intentar manipular la auditoría

## Desde la cuenta de la aplicación
```powershell
docker exec -it dba-u3-pg psql "postgresql://app_ventas:<REDACTED>@127.0.0.1/comercial?application_name=app-ventas-web" -c "DELETE FROM auditoria.cambios_clientes" -c "ALTER TABLE clientes DISABLE TRIGGER trg_auditoria_clientes"
```
Resultados:
```
ERROR:  permission denied for schema auditoria
ERROR:  must be owner of table clientes
```
La aplicación no puede borrar la auditoría (no tiene acceso al esquema) ni desactivar el disparador (solo lo puede el propietario de la tabla).

## Desde la cuenta de administrador
```sql
ALTER TABLE clientes DISABLE TRIGGER trg_auditoria_clientes;
UPDATE clientes SET rfc = 'GAMA780912GHI' WHERE id = 3;
ALTER TABLE clientes ENABLE TRIGGER trg_auditoria_clientes;
SELECT count(*) FROM auditoria.cambios_clientes;
```
El conteo se quedó en **3**: el cambio no quedó en la auditoría. Prueba adicional: el último evento auditado del cliente 3 (evento 1, 07:37:41 UTC) terminó en `GAMA780912ZZZ`, pero cuando después se hizo el cambio masivo de la Actividad 15, el evento 8 (08:21:20 UTC) registró `valores_antes` con `GAMA780912GHI`. Entre ambos eventos el RFC cambió sin que la auditoría lo viera.

## Rastro en la bitácora (`bitacora-lab01.log`)
```
2026-11-29 08:11:16.220 UTC [706] user=app_ventas db=comercial app=app-ventas-web client=127.0.0.1 LOG:  statement: ALTER TABLE clientes DISABLE TRIGGER trg_auditoria_clientes
2026-11-29 08:11:16.220 UTC [706] user=app_ventas ... ERROR:  must be owner of table clientes
2026-11-29 08:14:07.196 UTC [184] user=postgres db=comercial app=psql client=[local] LOG:  statement: ALTER TABLE clientes DISABLE TRIGGER trg_auditoria_clientes;
2026-11-29 08:14:07.201 UTC [184] user=postgres db=comercial app=psql client=[local] LOG:  statement: UPDATE clientes SET rfc = 'GAMA780912GHI' WHERE id = 3;
2026-11-29 08:14:07.206 UTC [184] user=postgres db=comercial app=psql client=[local] LOG:  statement: ALTER TABLE clientes ENABLE TRIGGER trg_auditoria_clientes;
```
La primera línea es el intento fallido de `app_ventas`: las sentencias se registran antes de ejecutarse, aunque luego fallen. Cuatro líneas en total (líneas 149, 153, 154 y 155 de la bitácora exportada).

Capturas: [cambios](../img/Parte%20B/Actividad14/cambios.png), [trigger-disable](../img/Parte%20B/Actividad14/trigger-disable.png), [consulta](../img/Parte%20B/Actividad14/consulta.png), [rastro-bitacora](../img/Parte%20B/Actividad14/rastro-bitacora.png).

## Cuadro de límites
| Mecanismo | Qué ofrece | Su debilidad |
|---|---|---|
| Tabla de auditoría | Detalle del dato (antes y después) | La puede desactivar el propietario de la tabla |
| Bitácora del servidor | Registra que el mecanismo se desactivó | La puede alterar quien controle el servidor |

## Preguntas
1. **¿Qué evidencia permite detectar que hubo un cambio sin auditar?** Dos fuentes: las líneas `DISABLE TRIGGER` / `ENABLE TRIGGER` y el `UPDATE` de la bitácora (líneas 153 a 155), y la discontinuidad en la auditoría, donde el último valor auditado del RFC (`ZZZ`) no coincide con el valor anterior del siguiente evento (`GHI`).
2. **¿Qué control administrativo (no técnico) reduciría este riesgo?** Separar roles: que quien opera la base no sea quien custodia la bitácora y la auditoría, enviar las bitácoras a un sistema externo administrado por otra área, y hacer revisiones periódicas de la bitácora (por ejemplo, buscar cualquier `DISABLE TRIGGER`) con autorización formal para cambios sobre el mecanismo de auditoría.
3. **Relación con la separación de funciones de la Unidad II.** El principio es que nadie debe poder realizar una operación sensible y además borrar su propio rastro. Aquí se aplica al mecanismo de auditoría: el administrador con control total puede desactivarlo, por lo que la protección debe ser organizativa y externa al servidor.
