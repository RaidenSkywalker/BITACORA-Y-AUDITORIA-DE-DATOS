# Informe LAB-01: Bitácoras y auditoría del dato en PostgreSQL

**Estudiante:** Zamora Serrano Irvin Donovan<br>
**grupo 4-3**<br>
**Materia:** Gestión de Seguridad y Desempeño de Bases de Datos, Unidad III<br>
**Escenario:** Comercializadora Norte S.A. de C.V. El reporte de facturación indica que el RFC de María García (id = 3) no coincide con el registrado originalmente. Dirección pregunta quién lo cambió, cuándo, desde qué aplicación o equipo, si hubo accesos fallidos antes y qué valor tenía el RFC.

---

## 1. Despliegue y situación inicial

El laboratorio se hizo en un equipo con Windows, usando VS Code, PowerShell y Docker Desktop. El servidor principal es el contenedor `dba-u3-pg`, con la imagen oficial `postgres:16` (PostgreSQL 16.15). Para la Parte C se creó un segundo contenedor, `dba-u3-pgaudit`, con una imagen derivada que instala pgaudit, para no modificar el servidor principal que continúa en el LAB-03. Los detalles están en el `README.md` y en `evidencias/02-colector.md` y `16-pgaudit.md`.

Antes de empezar, el servidor tenía la configuración de registro por defecto (`evidencias/01-configuracion-inicial.md`):

| Parámetro | Valor por defecto | Consecuencia |
|---|---|---|
| `logging_collector` | off | PostgreSQL no administra su propia bitácora; el destino lo decide Docker |
| `log_connections` / `log_disconnections` | off | No se registra quién se conecta |
| `log_statement` | none | No se registra ninguna sentencia |
| `log_line_prefix` | `%m [%p]` | Las líneas no traen usuario, base, aplicación ni IP |
| `log_timezone` | Etc/UTC | Las horas no coinciden con la hora local (UTC−7) |

Además, las reglas `host` de `pg_hba.conf` para 127.0.0.1 y ::1 usaban `trust`, así que ninguna conexión por red habría pedido contraseña y nunca habría un acceso fallido; se cambiaron a `scram-sha-256`.

**Por qué no podía responder a Dirección:** simulé el cambio del RFC como `app_ventas` y busqué evidencia (`evidencias/03-incidente-sin-bitacora.md`): la consulta a la bitácora devolvió 0 filas, ni siquiera la conexión. Los privilegios de la Unidad II permitían el cambio, porque la aplicación necesita actualizar clientes, pero responden *quién puede* hacer algo y no *quién lo hizo*. La auditoría no puede configurarse después para eventos que ya ocurrieron.

## 2. Configuración aplicada

| Parámetro | Valor | Cambio requiere | Justificación |
|---|---|---|---|
| `logging_collector` | on | **Reinicio** | El servidor administra sus propios archivos de bitácora y se pueden leer con `pg_current_logfile()` y `pg_read_file` en cualquier despliegue |
| `log_connections` | on | Recarga (solo afecta sesiones nuevas) | Registrar accesos exitosos y fallidos |
| `log_disconnections` | on | Recarga (solo afecta sesiones nuevas) | Registrar el fin y la duración de cada sesión |
| `log_line_prefix` | `%m [%p] user=%u db=%d app=%a client=%h ` | Recarga | Sin usuario, base, aplicación y cliente, una línea dice qué pasó pero no quién ni desde dónde |
| `log_statement` | `ddl` (Actividad 4) y luego `mod` (Actividad 7) | Recarga | `ddl` registra privilegios y estructura; `mod` agrega INSERT, UPDATE, DELETE. Se descartó `all` por volumen y por riesgo de registrar datos sensibles |
| `shared_preload_libraries` (Parte C) | `pgaudit` | **Reinicio** | pgaudit debe cargarse al arrancar |
| `pgaudit.log` / `pgaudit.role` / `pgaudit.log_relation` (Parte C) | `role, ddl` / `auditor_datos` / on | Recarga | Auditoría por sesión y de objeto sobre `rfc` y `telefono` |

Todo se aplicó con `ALTER SYSTEM`, que escribe en `postgresql.auto.conf` y funciona igual en cualquier despliegue. `pg_settings.source = configuration file` y `sourcefile = postgresql.auto.conf` confirmaron el origen. Detalles en `evidencias/04-configuracion-bitacora.md` y `sql/02-configuracion-bitacora.sql`.

**Dos matices observados.** Primero, la recarga es asíncrona y `log_connections` solo se vio con valor `on` después de reconectar la sesión. Segundo, la verificación final mostró que el servidor rotó su archivo de bitácora y la vista `dba.bitacora` dejó de ver la práctica (`evidencias/18-verificacion-final.md`): por eso se exportó el archivo vigente.

## 3. Eventos observados

Un ejemplo interpretado de cada tipo, tomado de `bitacora-lab01.log` (en UTC):

| Tipo | Línea | Interpretación |
|---|---|---|
| **Acceso** (fallido) | L21: `06:17:37.131 [294] user=app_ventas db=comercial app=[unknown] client=127.0.0.1 FATAL: password authentication failed for user "app_ventas"` con `DETAIL: ... pg_hba.conf line 119` | Alguien intentó entrar como `app_ventas` desde 127.0.0.1 con una contraseña incorrecta. Prueba el intento con ese nombre de rol, no que fuera la aplicación |
| **Acceso** (inexistente) | L24: `DETAIL: Role "usuario_inexistente" does not exist.` | El servidor lo anota en la bitácora, pero al cliente solo le dice "password authentication failed" para no revelar qué roles existen |
| **Privilegio** | L31 y L32: `statement: REVOKE UPDATE ON clientes FROM soporte_ana;` y `GRANT UPDATE ON clientes TO app_ventas;` (`user=postgres`) | `GRANT` y `REVOKE` quedan registrados con `ddl` |
| **Estructura** | L33: `statement: ALTER TABLE clientes ADD COLUMN segmento VARCHAR(20);` | Cambio de estructura hecho por el administrador |
| **Datos** | L50: `06:38:07.079 [385] user=app_ventas db=comercial app=app-ventas-web client=127.0.0.1 statement: UPDATE clientes SET telefono = '6679990000' WHERE id = 3` | Con `mod` aparecen quién, cuándo, desde dónde, con qué aplicación y qué sentencia. Con `ddl` el UPDATE del RFC no apareció (solo la conexión, L38–41) |
| **Error** | L58–59: `ERROR: permission denied for table clientes` y `STATEMENT: DELETE FROM clientes WHERE id = 5` (`user=soporte_ana`) | Un intento rechazado no causó daño, pero se audita porque puede indicar un error o una cuenta comprometida |
| **Configuración** | L46: `[1] ... parameter "log_statement" changed to "mod"` | Lo registra el proceso principal (PID 1) al recargar, no la sesión del administrador |

También se compararon `pg_stat_activity` (fotografía del momento) y la bitácora (historia): la sesión `reporte-mensual` de `soporte_ana` (PID 500) apareció en la vista mientras corría y desapareció al terminar, pero la bitácora conservó su conexión, desconexión y duración de 1:30.036 (`evidencias/09-pg-stat-activity.md`).

**Detalles de lectura de la bitácora.** La bitácora real escribe dos espacios después de `ERROR:`, `STATEMENT:` y `DETAIL:`, y el patrón de la guía tenía uno, por lo que no encontraba nada hasta usar `+`. Además, una búsqueda en la bitácora puede encontrarse a sí misma si su propia sentencia queda registrada (evidencia 14).

## 4. Auditoría del dato

**Diseño.** La tabla `auditoria.cambios_clientes` guarda: `id_evento`, `momento` (TIMESTAMPTZ), `usuario_sesion` (`session_user`), `usuario_efectivo` (`current_user`), `aplicacion` (`application_name`), `ip_cliente` (`inet_client_addr()`), `operacion`, `id_cliente`, `valores_antes` y `valores_despues` (JSONB con el registro completo). Cada campo responde una pregunta de Dirección (`evidencias/10-diseno-auditoria.md`). Vive en un esquema sin acceso para PUBLIC porque contiene RFC y es una copia de datos personales.

**Mecanismo.** Un disparador `AFTER INSERT OR UPDATE OR DELETE ... FOR EACH ROW` llama a `auditoria.registrar_cambio_cliente()`:
- `SECURITY DEFINER`: se ejecuta con los privilegios de su propietario. Así `app_ventas` provoca que se escriba en la auditoría sin tener acceso a ella (comprobado: `permission denied for schema auditoria` si intenta leerla o borrarla). Sin esto, el `INSERT` de la auditoría correría con los privilegios de `app_ventas` y fallaría, y con él el `UPDATE` de `clientes`.
- `SET search_path = pg_catalog, public`: obligatorio en toda función `SECURITY DEFINER`, para que nadie logre que la función use objetos con el mismo nombre en otro esquema y con privilegios de propietario.
- `session_user` frente a `current_user`: dentro de la función `current_user` devuelve el propietario (`postgres`), por lo que la auditoría usa `session_user` para saber quién provocó el cambio. El evento 1 muestra ambos: `usuario_sesion = app_ventas`, `usuario_efectivo = postgres`.

**Resultado del incidente auditado** (`evidencias/11-incidente-auditado.md`):

| Pregunta de Dirección | Respuesta |
|---|---|
| ¿Quién? | `app_ventas` |
| ¿Cuándo? | 2026-11-29 07:37:41.997 UTC (L128 de la bitácora coincide con el evento 1) |
| ¿Desde dónde? | 127.0.0.1, aplicación `app-ventas-web` |
| ¿Qué valor tenía antes? | `GAMA780912XYZ` (cambió a `GAMA780912ZZZ`) |

La consulta `jsonb_each` con `IS DISTINCT FROM` muestra exactamente qué campo cambió. La sentencia para restaurar el valor anterior es `UPDATE clientes SET rfc = 'GAMA780912XYZ' WHERE id = 3;` (documentada, no ejecutada). Las altas y bajas también quedan: Pedro Ruiz ya no está en `clientes`, pero su registro completo sigue en `valores_antes` del evento 3 (`evidencias/12-altas-bajas.md`).

## 5. Limitaciones

1. **Administrador con control total** (`evidencias/13-manipulacion.md`). La aplicación no pudo borrar la auditoría ni desactivar el disparador, pero el administrador sí: desactivó el disparador, cambió el RFC a `GAMA780912GHI` y lo reactivó, y el conteo de la auditoría se quedó en 3. Solo la bitácora lo delató (L153 a L155) y la discontinuidad entre el evento 1 (`ZZZ`) y el evento 8 (`antes = GHI`). Ningún mecanismo dentro del servidor protege contra quien lo controla; el control debe ser organizativo: separar a quien opera la base de quien custodia la evidencia y enviar las bitácoras a otro sistema.
2. **Lecturas** (`evidencias/14-limites.md`). `soporte_ana` leyó nombre, RFC y teléfono y no quedó ninguna sentencia: no hay disparador para `SELECT` y `mod` no registra consultas. Registrar lecturas exige `log_statement = 'all'` (mucho volumen y datos sensibles en la bitácora), una función que registre su uso (requiere cambiar la aplicación) o pgaudit.
3. **Volumen.** Un `UPDATE` masivo generó 1 línea en la bitácora y 5 filas en la auditoría; con un millón de registros serían un millón de filas, con costo de almacenamiento y de ejecución.
4. **Rol frente a persona.** La bitácora y la auditoría identifican el rol con que se autenticó la sesión, no a una persona. Si varios comparten `app_ventas`, no se distinguen. `application_name` lo declara el propio cliente y no es evidencia fuerte de identidad.
5. **pgaudit y superusuarios.** pgaudit no audita de forma confiable a los superusuarios (README oficial), lo que repite la limitación 1 (`evidencias/16-pgaudit.md`).

## 6. Riesgos de la bitácora

- **Secretos expuestos.** El `CREATE ROLE rol_temporal ... PASSWORD '...'` dejó la contraseña en texto claro y eliminar el rol no la borró. Con `\password` el cliente envía solo el resumen SCRAM. Al exportar la bitácora se sustituyó la contraseña por `<REDACTED>` antes de que saliera del servidor; el archivo exportado no contiene `Temporal_Practica` (`evidencias/17-exportacion.md`).
- **Datos personales en las sentencias.** Las sentencias se guardan con sus valores (RFC, teléfono), y pgaudit también registra el texto con valores literales. `log_statement = 'all'` convertiría la bitácora en un nuevo depósito de datos sensibles, sin la clasificación ni los controles de la tabla original.
- **Pérdida.** El servidor se reinició dos veces y rotó su archivo: la vista `dba.bitacora` solo lee el archivo vigente y la verificación final devolvió 0 aunque los eventos existían. Conservar la bitácora solo en el servidor que la produce arriesga perderla justo cuando hay un incidente. Se exportó el archivo y se calculó su hash SHA-256 (`8de928f4…b9ab0`), que permite *detectar* una modificación pero no impedirla, por lo que el hash debe guardarse donde no lo controle quien puede alterar el archivo.
- **Acceso de terceros.** `pg_read_file` lee cualquier archivo que pueda leer el servidor, por eso solo la usa un superusuario, y la vista `dba.bitacora` está en un esquema sin acceso para PUBLIC. La bitácora debe leerla solo el administrador o el responsable de la evidencia.
- **Ruido de errores propios.** Los errores de sintaxis también se registran con su sentencia completa (evidencia 14), por lo que conviene revisar la bitácora antes de subirla a un repositorio.

## 7. Cronología y conclusión

La cronología completa, con 30 eventos de los seis tipos, las horas en UTC y los huecos declarados, está en `evidencias/15-cronologia.md`. En resumen, de los cuatro cambios del RFC de María García:

| Cambio | ¿Se puede demostrar quién lo hizo y el valor anterior? |
|---|---|
| Act. 3 (`XXX`), sin registro configurado | **No hay evidencia**: ni quién, ni cuándo, ni valor anterior |
| Act. 7 (`XYZ`), con `ddl` | **No hay evidencia directa**: solo la conexión de `app_ventas` (L38–41). El evento 1 de la auditoría confirma que el valor existió, no quién lo puso |
| Act. 12 (`ZZZ`), con disparador | **Sí**: `app_ventas`, 127.0.0.1, `app-ventas-web`, 07:37:41 UTC, valor anterior `XYZ` |
| Act. 14 (`GHI`), disparador desactivado | **Quién sí** (`postgres`, bitácora L154); **valor anterior no registrado** (inferido: `ZZZ`) |

**Conclusión.** Con esta configuración (bitácora con prefijo completo, `log_statement = 'mod'` y el disparador activo) *sí* puede demostrarse quién cambió un dato sensible, cuándo, desde dónde y qué valor tenía antes, siempre que lo haga un rol sin control del servidor y que el mecanismo siga activo. No puede demostrarse el dato si el cambio ocurrió antes de configurar la auditoría, ni cuando lo hace un administrador que desactiva el disparador (solo queda el rastro en la bitácora), ni las lecturas sin pgaudit o `all`. La evidencia solo sirve si se registra, se conserva (exportación y hash) y se interpreta, y el mecanismo complementario debe ser organizativo y externo al servidor.

---

## Preguntas de reflexión

1. **¿Por qué la auditoría no puede configurarse después de un incidente para investigarlo?** Porque solo registra los eventos que ocurren mientras está activa. El cambio de la Actividad 3 se hizo sin registro y no hay forma de reconstruirlo: el servidor no tiene usuario, hora ni sentencia, y un evento que no se registró no tiene hora, se declara como hueco.
2. **¿Por qué conviene que la bitácora la administre el propio servidor y no el mecanismo de despliegue?** Con `logging_collector = on`, PostgreSQL escribe sus propios archivos en `log_directory` y los puede leer con funciones del motor igual en cualquier plataforma. Si no, el destino lo decide el despliegue (la salida del contenedor, un archivo del script de arranque) y la evidencia queda fuera del control del servidor y con comportamientos distintos según la plataforma.
3. **¿Por qué el prefijo de línea es tan importante como el nivel de `log_statement`?** El nivel decide *qué* se registra y el prefijo decide si la línea dice *quién, dónde y con qué*. Con el prefijo por defecto (`%m [%p]`) una sentencia registrada diría qué pasó pero no quién ni desde dónde. Con `user=%u db=%d app=%a client=%h`, cada línea puede responder las preguntas de Dirección.
4. **¿Qué diferencia práctica hay entre registrar la sentencia y registrar el cambio en el dato?** La sentencia (bitácora) dice qué se ejecutó (`UPDATE ... SET telefono = '6679990000'`) pero no el valor anterior ni cuántos registros cambiaron en el dato. El cambio en el dato (tabla de auditoría) guarda el valor anterior y el nuevo por cada fila afectada, lo que permite revertir con certeza. Un `UPDATE` masivo produjo 1 línea de bitácora y 5 filas de auditoría.
5. **¿Qué evidencia ofrece `pg_stat_activity` que no ofrece la bitácora, y viceversa?** `pg_stat_activity` muestra el estado actual: quién está conectado, qué consulta corre y desde cuándo, incluso si todavía no terminó. La bitácora conserva la historia: cuando la sesión termina, su fila desaparece de la vista pero sus conexiones, errores y duración siguen en la bitácora (`reporte-mensual`, PID 500).
6. **Si el administrador puede cambiar `log_statement` a `none` y desactivar el disparador, ¿quién audita al administrador?** Ningún mecanismo interno lo hace de forma confiable. Quedan rastros (la sentencia y el `parameter ... changed to` en la bitácora, y la discontinuidad en la auditoría), pero quien controla el servidor puede intentar alterarlos. Debe auditarlo alguien externo: enviar las bitácoras en tiempo real a un sistema administrado por otra área, separar a quien opera la base de quien custodia la evidencia, guardar los hashes fuera del alcance del administrador y revisar periódicamente las acciones sobre el propio mecanismo de auditoría.