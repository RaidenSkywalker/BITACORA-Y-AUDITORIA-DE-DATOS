# Evidencia 17: Exportar y conservar la bitácora

**Estudiante:** Zamora Serrano Irvin Donovan (grupo 4-3)
**Actividad:** 16, Exportar y conservar la bitácora

## Archivos de bitácora en el servidor
```sql
SELECT name, size, modification FROM pg_ls_logdir() ORDER BY modification;
```
Resultado: dos archivos.

| Archivo | Tamaño | Contenido |
|---|---|---|
| `postgresql-2026-11-29_050917.log` | 1352 bytes | 13 líneas: solo arranque y apagado del servidor (05:09:17 a 05:10:37 UTC), sin eventos de la práctica |
| `postgresql-2026-11-29_051038.log` | 23096 bytes | Archivo vigente: contiene toda la evidencia de las Actividades 3 a 15 |

Solo se exportó el archivo `..._051038.log`, porque el otro no contiene evidencia de la práctica.

Capturas: [Paso0](../img/Parte%20B/Actividad16/Paso0.png).

## Exportación (PowerShell, versión adaptada a Windows)
El comando de la guía usa `>`, que en PowerShell puede guardar el archivo con otra codificación y cambiar su hash. Para evitarlo hice que el servidor escribiera el archivo y lo copié con Docker, sustituyendo la contraseña **antes** de que el texto saliera del servidor:
```powershell
docker exec dba-u3-pg psql -U postgres -d comercial -At -o /tmp/bitacora-lab01.log -c "SELECT replace(pg_read_file(pg_current_logfile()), '<contraseña de rol_temporal>', '<REDACTED>')"
docker cp dba-u3-pg:/tmp/bitacora-lab01.log LAB-01\evidencias\bitacora-lab01.log
```
(la contraseña real del rol temporal se omite aquí).

## Revisión del archivo exportado
- Archivo de texto ASCII, 171 líneas (170 no vacías), saltos de línea LF.
- Búsqueda de `Temporal_Practica`: **0 coincidencias**.
- Búsqueda de `<REDACTED>`: **1 coincidencia**, en la línea 34:
```
2026-11-29 06:27:28.821 UTC [184] user=postgres db=comercial app=psql client=[local] LOG:  statement: CREATE ROLE rol_temporal LOGIN PASSWORD '<REDACTED>';
```
- Búsqueda de otras contraseñas de práctica (`Practica_`) en el archivo: **0 coincidencias**.
- El repositorio tiene un `.gitattributes` con `LAB-01/evidencias/bitacora-lab01.log -text`, para que Git no convierta los saltos de línea (LF a CRLF) y el hash no deje de coincidir.

## Hash SHA-256
```powershell
Get-FileHash LAB-01\evidencias\bitacora-lab01.log -Algorithm SHA256
```
```
8de928f430c5f5ca9eb03358d38352d0ad1fe9ff7474e13d464a9193877b9ab0  bitacora-lab01.log
```
Guardado en `evidencias/bitacora-lab01.sha256`. Comprobé que el archivo que está en el repositorio genera el mismo hash.

Capturas: [captura 1](../img/Parte%20B/Actividad16/%7B290F84C6-B4B7-41D4-AA3B-1B853787F124%7D.png), [captura 2](../img/Parte%20B/Actividad16/%7B7A93010C-FB61-4CFB-8D77-352C093CD6C8%7D.png).

## Preguntas
1. **Un resumen SHA-256, ¿impide que alguien modifique la bitácora? ¿Qué permite demostrar?** No impide nada. Permite **detectar** una modificación: si cambia aunque sea un carácter del archivo, el hash cambia por completo, y basta compararlo con el hash original.
2. **¿Dónde debería guardarse el hash para ser útil?** Fuera del alcance de quien puede alterar la bitácora: en un sistema o repositorio controlado por otra persona o área (por ejemplo, el responsable de seguridad, o un servicio de custodia con registro de cambios). Si el hash está en el mismo lugar que el archivo, quien lo modifica puede recalcular y reemplazar ambos.
3. **NIST SP 800-92: ¿qué riesgos tiene conservar la bitácora solo en el servidor que la produce?** Pérdida (reinstalación del servidor, falla del disco o rotación de archivos), manipulación o borrado por quien administra ese servidor, y destrucción de la evidencia justo cuando hay un incidente, que es cuando más se necesita. Este laboratorio lo mostró: el servidor rotó a un archivo nuevo y `dba.bitacora` dejó de ver los eventos exportados.
4. **¿Cuánto tiempo conservaría esta bitácora?** Propongo 12 meses como mínimo en almacenamiento accesible y hasta 24 en archivo, porque un cambio indebido de datos de clientes (como el RFC) puede detectarse semanas o meses después, cuando facturación o un cliente lo reporta. El plazo exacto debería ajustarse a requisitos legales o contractuales y al costo de almacenar una bitácora que puede contener datos personales; el criterio formal se completa en el LAB-03.
