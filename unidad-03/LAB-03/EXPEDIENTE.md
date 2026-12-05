# Expediente de auditoría interna — Base comercial

**Responsable del expediente:** Zamora Serrano Irvin Donovan (DBA, grupo 4-3)<br>
**Empresa (ficticia):** Comercializadora Norte S.A. de C.V.<br>
**Fecha de elaboración:** 30-11-2026

Las referencias de evidencia usan rutas relativas a `LAB-03/` y, para la bitácora, el archivo y la línea (por ejemplo, `E5 051038 L31` es la línea 31 de `evidencias/E5-bitacora-postgresql-2026-11-29_051038.log`; `E5 070147` es `E5-bitacora-postgresql-2026-12-04_070147.log`).

## 1. Alcance

| Elemento | Detalle |
|---|---|
| Sistemas | PostgreSQL 16.15 (Debian 16.15-1.pgdg13+2), contenedor Docker `dba-u3-pg`, base `comercial`; MongoDB 7.0.48 Community, contenedor Docker `dba-u3-mongo`. Un tercer contenedor, `dba-u3-pgaudit` (PostgreSQL 16.16 con pgaudit 16.2), se usó solo para la Parte C del LAB-01 |
| Forma de despliegue | Contenedores Docker en un equipo con Windows (Docker Desktop) |
| Periodo revisado | 2026-11-29 al 2026-12-04 (marcas de tiempo en UTC) |
| Responsable | Zamora Serrano Irvin Donovan, en el papel de DBA (custodio, no propietario de los datos) |
| Solicitudes atendidas | A1 a A6 de la sección 5 de la guía del LAB-03 |

## 2. Configuración de auditoría (A3)

| Mecanismo | Configuración | Evidencia |
|---|---|---|
| Bitácora de PostgreSQL | `logging_collector = on`, `log_connections = on`, `log_disconnections = on`, `log_statement = mod`, `log_line_prefix = %m [%p] user=%u db=%d app=%a client=%h ` | `E1-configuracion-registro.txt` (hash en `evidencias/hashes-E1-E4.sha256`); cambios de parámetros: `E5 051038 L14–17` (05:40:23 UTC) y `L46` (06:35:58 UTC) |
| Auditoría del dato (disparador) | `trg_auditoria_clientes` habilitado (`tgenabled = O`); `auditoria.cambios_clientes` guarda antes, después, usuario, aplicación, IP y momento | `E3-disparadores.txt`; `E4-muestra-auditoria.txt` (10 eventos) |
| Auditoría de objeto (pgaudit) | Solo en `dba-u3-pgaudit`, sobre `rfc` y `telefono`; **no** está activo en `dba-u3-pg` | LAB-01 `evidencias/16-pgaudit.md` |
| Privilegios vigentes | `app_ventas` SELECT, UPDATE; `soporte_ana` SELECT | `E2-privilegios.txt` |
| MongoDB | Perfilador (nivel 0 al arrancar; nivel 2 en la Actividad 3 y nivel 1 con filtro después); bitácora de mongod en la salida estándar; instantáneas de privilegios como control compensatorio | `E6-mongodb/` (`system-profile-actividad3.json`, `system-profile.json`, `bitacora-mongod.log`, `mongod-docker-logs.log`) y LAB-02 `evidencias/06-correlacion.md` y `07-privilegios-control-compensatorio.md` |

## 3. Bitácora interpretada (A3, A5)

Cuatro eventos interpretados (tipo de evento según LAB-01, sección 4.2). Horas en UTC.

### 3.1 Incidente del RFC de María García (id = 3): sin evidencia y con evidencia
| Cambio | Quién | Cuándo | Desde dónde | Qué prueba |
|---|---|---|---|---|
| RFC a `GAMA780912XXX` (LAB-01 Act. 3, `log_statement = none`) | **No hay evidencia** | No hay evidencia | No hay evidencia | Que sin bitácora configurada no se puede demostrar el cambio |
| RFC a `GAMA780912XYZ` (LAB-01 Act. 7, nivel `ddl`) | **No hay evidencia directa**: solo la conexión de `app_ventas` (`E5 051038 L38–41`, 06:33:37) | 06:33:37 (conexión) | 127.0.0.1, `app-ventas-web` | Una conexión, no la sentencia |
| RFC a `GAMA780912ZZZ` (LAB-01 Act. 12, con disparador) | **`app_ventas`** | **2026-11-29 07:37:41.997** | 127.0.0.1, `app-ventas-web` | Estaba autorizado el acceso, pero no el cambio: `E4` evento 1 y `E5 051038 L128` coinciden; el valor anterior era `GAMA780912XYZ` |
| RFC a `GAMA780912GHI` (LAB-01 Act. 14, disparador desactivado) | **`postgres`** | 2026-11-29 08:14:07 | sesión local | La auditoría de datos **no** lo registró (`E5 051038 L153–155`) |

Tipo de evento de los cambios con efecto: **Datos**. Fuente de la interpretación: LAB-01 `evidencias/15-cronologia.md` y `11-incidente-auditado.md`.

### 3.2 Desactivación del disparador de auditoría (tipo: Estructura)
- **Quién:** `postgres` (`E5 051038 L153`, `ALTER TABLE clientes DISABLE TRIGGER trg_auditoria_clientes`); `app_ventas` lo intentó antes y falló (`L149`, `L150: must be owner of table clientes`).
- **Cuándo:** 2026-11-29 08:14:07 UTC (el intento fallido, a las 08:11:16).
- **Desde dónde:** sesión local (`client=[local]`, aplicación `psql`).
- **Qué prueba:** que un administrador con control total puede apagar la auditoría de datos y que solo la bitácora deja rastro. Entre `L153` y `L155` (reactivación) el `UPDATE` de `L154` no quedó en `auditoria.cambios_clientes`.

### 3.3 Intento de acceso fallido (tipo: Acceso)
- **Quién:** alguien que usó el rol `app_ventas` con una contraseña incorrecta (`E5 051038 L21`) y otro intento con un rol inexistente, `usuario_inexistente` (`L24`).
- **Cuándo:** 2026-11-29 06:17:37 y 06:18:09 UTC.
- **Desde dónde:** 127.0.0.1; aplicación `[unknown]` (no declarada).
- **Qué prueba:** que alguien intentó autenticarse con esos nombres; **no** prueba que fuera la aplicación de ventas (la bitácora registra el rol, no a la persona). El `DETAIL` de la línea 24 (`Role "usuario_inexistente" does not exist`) se ve en la bitácora y no en el mensaje al cliente.

### 3.4 Cambio de estructura autorizado (tipo: Estructura)
- **Quién:** `postgres` (`E5 070147 L52`, `ALTER TABLE clientes ADD COLUMN IF NOT EXISTS canal_alta VARCHAR(20)`).
- **Cuándo:** 2026-12-04 07:50:12 UTC.
- **Desde dónde:** sesión local (`psql`).
- **Qué prueba:** que el cambio tiene folio **CAM-2026-014**, aprobado por el Comité de cambios, y se ejecutó dentro de su ventana (`dentro_de_ventana = t`). Es el único cambio de la conciliación con folio (sección 7).

## 4. Elementos de gobierno (A1, A2)

| Elemento | Resultado | Evidencia |
|---|---|---|
| Responsables | Propietario, custodio y usuarios de siete conjuntos de datos | `evidencias/02-responsables.md` |
| Catálogo | Siete conjuntos de dos motores (CAT-01 a CAT-07) | `evidencias/04-catalogo.md`, `sql/03-inventario-tablas.sql` |
| Diccionario | 11 columnas de `clientes` con `COMMENT` en el motor, clasificación y finalidad | `evidencias/03-diccionario.md`, `evidencias/diccionario-clientes.csv`, `evidencias/diccionario-clientes-antes-CAM-2026-014.csv` |

**Columnas sensibles de `clientes`** (A2): `nombre`, `correo`, `telefono`, `rfc`, `edad`, `ciudad` y `codigo_postal` son datos personales; `rfc` y `telefono` se tratan con mayor control (pgaudit con rol auditor y vista enmascarada para soporte).

## 5. Conservación (A3)

Criterio por tipo de registro: accesos, modificaciones de datos, bitácora de mongod y exportaciones de `system.profile`, **12 meses**; cambios de privilegios y de estructura, `auditoria.cambios_clientes` e instantáneas de privilegios, **24 meses, plazo a confirmar con el área jurídica**. Todos con copia exportada y hash (Seguridad de la información) fuera del servidor. El conflicto con la eliminación de datos personales queda como decisión pendiente del propietario y jurídico. Evidencia: `evidencias/05-conservacion.md`, `E5-bitacora-postgresql.sha256`, `E6-mongodb/hashes.sha256`.

## 6. Políticas (A4)

| ID | Política | Archivo | Evidencia que nombra |
|---|---|---|---|
| POL-01 | Acceso | `politicas/POL-01-acceso.md` | `E2`, `E5 051038 L31–32`; no existe tabla de solicitudes de acceso |
| POL-02 | Respaldo | `politicas/POL-02-respaldo.md` | Hoy no existe registro de respaldos (Unidad V) |
| POL-03 | Retención | `politicas/POL-03-retencion.md` | `evidencias/05-conservacion.md`, hashes de E5 y E6; no existe acta de destrucción |
| POL-04 | Restauración | `politicas/POL-04-restauracion.md` | Hoy no existe registro de restauraciones |
| POL-05 | Uso de datos sensibles | `politicas/POL-05-datos-sensibles.md` | LAB-01 `16-pgaudit.md`, `E6-mongodb/system-profile-actividad3.json`, `E4`; pgaudit solo en `dba-u3-pgaudit` |
| POL-06 | Cambios en producción | `politicas/POL-06-cambios-produccion.md` | `gobierno.solicitudes_cambio` (CAM-2026-014), `E5 070147 L52`, `evidencias/06-conciliacion.md` |

## 7. Conciliación de cambios (A5)

Se conciliaron **21 sentencias** de estructura y privilegios de los cinco archivos de bitácora (`evidencias/06-conciliacion.md`):

| Resultado | Cantidad |
|---|---|
| Con folio y autorizadas (CAM-2026-014) | **1** |
| Sin folio: preparación de los laboratorios | 13 |
| Sin folio: intentos fallidos sin efecto (`DROP ROLE soporte_ana`, `CREATE EXTENSION pgaudit`) | 2 |
| Sin folio: intento bloqueado de un usuario de la aplicación (`DISABLE TRIGGER` por `app_ventas`) | 1 |
| Sin folio: hallazgos con efecto (contraseña en la bitácora, cambio de configuración del registro, desactivación y reactivación del disparador) | 4 |

El registro de cambios (`gobierno.solicitudes_cambio`) se creó apenas en esta actividad, por lo que los cambios anteriores no podían tener folio. **Huecos declarados:** antes de las 05:40:23 UTC del 29-nov `log_statement` era `none`; con `ddl` no se registraban modificaciones de datos; hay un apagado no limpio (`E5 ..._2026-11-30_012725.log` L5–6) y marcas de tiempo no monótonas en dos archivos.

## 8. Hallazgos

Severidades: Alta, Media o Baja. Ningún hallazgo se corrigió en silencio: los registros con errores de la Actividad 1 permanecen en `clientes` (ids 7 y 8).

| ID | Hallazgo | Fuente | Severidad | Impacto | Recomendación | Decisión requerida de |
|---|---|---|---|---|---|---|
| H-01 | **Calidad de datos:** 7 problemas en 2 registros (duplicado por correo 1 y 7; RFC incompleto en el 7 y ausente en el 8; correo inválido, edad `-3`, teléfono y código postal incompletos en el 8) | `evidencias/01-calidad.md` | Media | Facturación y contacto con datos erróneos; riesgo de RFC incorrecto | Escalar al propietario; agregar restricciones (`UNIQUE`, `CHECK`, `NOT NULL`) con folio de cambio | Gerencia Comercial |
| H-02 | **Desactivación del disparador de auditoría** y cambio de RFC sin auditar; intento previo de `app_ventas` | `E5 051038 L149–155`; LAB-01 `13-manipulacion.md` | **Alta** | Se pierde la evidencia de cambios de datos; solo la bitácora lo delata y vive en el mismo servidor | Separar funciones: quien opera no custodia la auditoría; enviar las bitácoras a un sistema externo; alerta ante `DISABLE TRIGGER` | Seguridad de la información |
| H-03 | **Cambios de estructura, privilegios y configuración sin folio:** 20 de 21 no tienen solicitud aprobada (el registro de cambios no existía) | `evidencias/06-conciliacion.md` | Media | No se puede demostrar que estaban autorizados | Exigir folio previo (POL-06) y conciliación mensual por una persona distinta del DBA | Comité de cambios |
| H-04 | **Contraseña en texto claro en la bitácora** (`CREATE ROLE rol_temporal ... PASSWORD`); eliminar el rol no la borra | `E5 051038 L34` (redactada en la copia exportada) | **Alta** | Cualquiera que lea la bitácora original obtiene el secreto | No escribir contraseñas en sentencias (`\password`); restringir la lectura de bitácoras; sustituir antes de exportar | Seguridad de la información |
| H-05 | **Lecturas de datos sensibles no auditadas** en PostgreSQL: con `log_statement = mod` un `SELECT` de RFC no deja rastro; pgaudit solo está en `dba-u3-pgaudit` | LAB-01 `14-limites.md` y `16-pgaudit.md` | Media | No se puede demostrar quién consultó RFC y teléfonos | Habilitar pgaudit con rol auditor en el servidor principal (POL-05), evaluando volumen | Seguridad y Gerencia Comercial |
| H-06 | **MongoDB Community sin auditoría nativa:** los cambios de privilegios no se atribuyen (0 y 0 en perfilador y bitácora); las instantáneas detectan pero no atribuyen | LAB-02 `07-privilegios-control-compensatorio.md` y `10-respuesta-direccion.md` | **Alta** | No se sabe quién concedió `dbAdmin` a `app_ventas` | Evaluar Enterprise o Atlas (M10 o superior) o aceptar formalmente el riesgo; mantener las instantáneas con escritura restringida | Dirección de TI y Seguridad |
| H-07 | **El perfilador de MongoDB no conserva evidencia:** el nivel volvió a 0 tras el reinicio, `system.profile` es de 1 MB y `getLog` pasó de 453 a 81 eventos | LAB-02 `08-conservacion.md` | Media | Pérdida silenciosa de evidencia | Exportar periódicamente con hash; configurar `systemLog` y `operationProfiling` persistentes | Seguridad de la información |
| H-08 | **Huecos y desorden en la bitácora de PostgreSQL:** 5 archivos por rotación, un apagado no limpio y marcas de tiempo no monótonas (`012725` L1 frente a L13; `070147` L10 frente a L11); `dba.bitacora` solo lee el archivo vigente | `E5 ..._2026-11-30_012725.log`, `E5 070147`; `evidencias/06-conciliacion.md` | Media | El orden cronológico no se puede garantizar; posibles eventos perdidos. La causa del desajuste del reloj no se verificó | Sincronizar el reloj del servidor y alertar apagados no limpios; leer todos los archivos (script `04-registro-cambios.sql`) | Seguridad de la información y DBA |
| H-09 | **`soporte_ana` con `SELECT` directo sobre `clientes`** (incluye `rfc`, `telefono` y `correo`); a confirmar contra la matriz de la Unidad II si debía usar la vista enmascarada | `E2-privilegios.txt` | Media | Acceso a datos personales completos de un rol de solo consulta | Revisar el privilegio y, si corresponde, revocar y usar la vista enmascarada | Gerencia Comercial |
| H-10 | **Inconsistencia documental:** `fecha_alta` es `date` pero su comentario dice "fecha y hora" | `evidencias/03-diccionario.md` | Baja | Descripción imprecisa del dato | Corregir el comentario con folio | Gerencia Comercial |
| H-11 | **Intentos no autorizados que fallaron:** `DISABLE TRIGGER` por `app_ventas`, `DROP ROLE soporte_ana` y `CREATE EXTENSION pgaudit` en el servidor principal | `E5 051038 L149, L61, L177` | Baja | Sin efecto, pero indican acciones no previstas | Revisar el origen de cada intento; los controles funcionaron | Seguridad de la información |

## 9. Limitaciones conocidas y riesgos aceptados (A6)

**Verificado en los laboratorios:**

| Limitación | Evidencia | Quién debería aceptarla formalmente |
|---|---|---|
| El administrador con control total puede desactivar el disparador y alterar el registro; la bitácora vive en el mismo servidor | `E5 051038 L153–155` (H-02) | Dirección de TI y Seguridad |
| Las lecturas de datos sensibles no se auditan sin pgaudit o `log_statement = all` | LAB-01 `14-limites.md` (H-05) | Seguridad y Gerencia Comercial |
| La auditoría puede generar un volumen enorme tras un `UPDATE` sin `WHERE` (1 línea de bitácora y 5 filas de auditoría) | LAB-01 `14-limites.md` | Seguridad de la información |
| La bitácora y las exportaciones pueden contener datos personales y secretos | `E5 051038 L34` (H-04) | Seguridad de la información |
| MongoDB Community no tiene auditoría nativa; el perfilador no persiste y las instantáneas no atribuyen | LAB-02 (H-06, H-07) | Dirección de TI y Seguridad |
| `application_name` lo declara el cliente y no es evidencia fuerte de identidad; la bitácora identifica roles, no personas | LAB-01 `11-incidente-auditado.md` | Seguridad de la información |
| La conciliación no puede cubrir periodos sin registro (hueco 1) ni garantizar el orden por las marcas de tiempo (H-08) | `evidencias/06-conciliacion.md` | Seguridad y Auditoría interna |

**Documentado, no practicado:**
- La auditoría nativa de MongoDB Enterprise y Atlas (REF-U3-04): se describe en LAB-02 `09-comparacion.md`, pero no se probó.
- Los respaldos, las restauraciones y su verificación (POL-02 y POL-04): se estudian en la Unidad V.
- Los plazos legales de conservación: quedan como "Plazo a confirmar con el área jurídica".
- La integración de las bitácoras con un sistema externo y la alerta automática ante cambios al mecanismo de auditoría.

## 10. Índice de evidencias

**Bitácora y evidencias técnicas de PostgreSQL**
| Archivo | SHA-256 |
|---|---|
| `evidencias/E1-configuracion-registro.txt` | `3b62e8983a99bee6954bfa5c91e3648fdf3f362d256020867c233912172693ba` |
| `evidencias/E2-privilegios.txt` | `6077d47aea0356ea219afe0f2267fe920421114e81ce658f054859e6246b8808` |
| `evidencias/E3-disparadores.txt` | `50440894270faeca401c5cdc79dc4f611547bff40804e6fda6ebed7c744c813a` |
| `evidencias/E4-muestra-auditoria.txt` | `07304c70639a02afa4082d14cf0e2a7baa15f93b03934c5dda4078f340e84156` |
| `evidencias/E5-bitacora-postgresql-2026-11-29_050917.log` | `c1ec34f9b0e1daa210683f5e3649dcfe58099fa74a8b212f965c75fdbd8ac034` |
| `evidencias/E5-bitacora-postgresql-2026-11-29_051038.log` | `d2333e586ac8865b339346184f65b902ebf30cf973cc09c5932c8afb84bea145` |
| `evidencias/E5-bitacora-postgresql-2026-11-30_012725.log` | `cb5d01ad26b0a65865a0458867670c6b18b64d2e9110dc0fbaadab493ef637c0` |
| `evidencias/E5-bitacora-postgresql-2026-11-30_035433.log` | `f508c0bd14193be95ce41b607b3cd682da9b205647c59bd19bfe36af4f42fa4f` |
| `evidencias/E5-bitacora-postgresql-2026-12-04_070147.log` | `c6aae223d040477a5233a97450835c064a6c714e74feeb003113a01c80d9eda4` |
| `evidencias/E5-bitacora-postgresql.log` (UTF-16, copia parcial) | `25f594d555a5c3265e06b0267f6d743e866c62d2e03501dd27807dd23fcee56e` |

**Diccionarios**
| Archivo | SHA-256 |
|---|---|
| `evidencias/diccionario-clientes.csv` | `24d7252db789b7b95294776dcf3cf4d3787ab19ba42ca8766107bc3d3056e36e` |
| `evidencias/diccionario-clientes-antes-CAM-2026-014.csv` | `c382cdbd41c091778b904663d408abe64f295be9344e250f67f3fb9e384e7dee` |

**Evidencias de MongoDB (E6)**
| Archivo | SHA-256 |
|---|---|
| `evidencias/E6-mongodb/system-profile-actividad3.json` | `2390e904a2a1370136816d3d0b3690deff54532c6fe5aae0812c26bebcf1a9a3` |
| `evidencias/E6-mongodb/system-profile.json` | `3bab521450e2e3c3dcba6b045c5b36844bc8ff2634d78418bc4ab812c8ed298e` |
| `evidencias/E6-mongodb/bitacora-mongod.log` | `e0c08c2750e470d73594b6436e545ead8898ec1054d816295cd780b4e6e19489` |
| `evidencias/E6-mongodb/mongod-docker-logs.log` | `319c65f16778532544e6e5e0de83a4fea6d520fa04cc20049a36a16f7b4eacb0` |
| `evidencias/E6-mongodb/09-comparacion.md` | `9f0b1d7d2be04672ee1fdd40a1b62420dd26c697bc9fa56424abefa01ebc564a` |

**Scripts SQL:** `sql/01-verificaciones-calidad.sql`, `sql/02-comentarios-diccionario.sql`, `sql/03-inventario-tablas.sql`, `sql/04-registro-cambios.sql`.

**Documentos redactados:** `evidencias/01-calidad.md` a `08-reflexion.md` y `politicas/POL-01` a `POL-06`. Los hashes de los archivos exportados se comprobaron contra `E5-bitacora-postgresql.sha256`, `E6-mongodb/hashes.sha256` y `evidencias/hashes-E1-E4.sha256`.
