# Evidencia 06: Cambios de privilegios y de estructura

**Estudiante:** Zamora Serrano Irvin Donovan (grupo 4-3)
**Actividad:** 6, Cambios de privilegios y de estructura (con `log_statement = 'ddl'`)

## Comandos ejecutados (sesión de administrador)
```sql
REVOKE UPDATE ON clientes FROM soporte_ana;
GRANT UPDATE ON clientes TO app_ventas;
ALTER TABLE clientes ADD COLUMN segmento VARCHAR(20);
CREATE ROLE rol_temporal LOGIN PASSWORD '<REDACTED>';
DROP ROLE rol_temporal;
```
Script: `sql/03-privilegios-estructura.sql`. La contraseña real de práctica se sustituyó por `<REDACTED>`.

Capturas: [permisos](../img/Parte%20A/Actividad6/permisos.png), [rol-temp](../img/Parte%20A/Actividad6/rol-temp.png), [consulta-bitacora](../img/Parte%20A/Actividad6/consulta-bitacora.png).

## Líneas de la bitácora (`bitacora-lab01.log`, líneas 31 a 35)
```
2026-11-29 06:26:01.241 UTC [184] user=postgres db=comercial app=psql client=[local] LOG:  statement: REVOKE UPDATE ON clientes FROM soporte_ana;
2026-11-29 06:26:10.281 UTC [184] user=postgres db=comercial app=psql client=[local] LOG:  statement: GRANT UPDATE ON clientes TO app_ventas;
2026-11-29 06:26:20.633 UTC [184] user=postgres db=comercial app=psql client=[local] LOG:  statement: ALTER TABLE clientes ADD COLUMN segmento VARCHAR(20);
2026-11-29 06:27:28.821 UTC [184] user=postgres db=comercial app=psql client=[local] LOG:  statement: CREATE ROLE rol_temporal LOGIN PASSWORD '<REDACTED>';
2026-11-29 06:27:38.474 UTC [184] user=postgres db=comercial app=psql client=[local] LOG:  statement: DROP ROLE rol_temporal;
```
En el servidor la contraseña quedó en texto claro en la cuarta línea y eliminar el rol no la borró de la bitácora. Por eso, al exportar el archivo, la sustituí por `<REDACTED>` antes de que saliera del servidor (Actividad 16).

**Contraste con `\password`:** este metacomando calcula el resumen SCRAM en el cliente y envía al servidor solo ese resumen. Si `log_statement` hubiera estado activo cuando asigné las contraseñas de `app_ventas` y `soporte_ana`, la bitácora habría mostrado un hash `SCRAM-SHA-256$...` y no la contraseña.

## Preguntas
1. **Tipo de evento de las tres primeras sentencias.** `REVOKE` y `GRANT` son eventos de *privilegio*; `ALTER TABLE ... ADD COLUMN` es un evento de *estructura*.
2. **¿Por qué GRANT y REVOKE quedan registrados con `ddl`?** Porque el nivel `ddl` incluye `CREATE`, `ALTER`, `DROP` y también `GRANT`, `REVOKE` y `COMMENT`.
3. **Si la bitácora contiene contraseñas, ¿quién debería poder leerla?** Solo el administrador o el responsable de custodiar la evidencia, con el mismo cuidado que una credencial: sin copiarla ni subirla a un repositorio sin revisarla. Se relaciona con la gestión de secretos de la Unidad II (acceso mínimo, secretos fuera de las sentencias y de los repositorios).
