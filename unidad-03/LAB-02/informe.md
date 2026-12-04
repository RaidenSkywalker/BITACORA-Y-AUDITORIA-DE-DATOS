# Informe LAB-02: Trazabilidad en MongoDB Community

**Estudiante:** Zamora Serrano Irvin Donovan<br>
**grupo 4-3**<br>
**Materia:** Gestión de Seguridad y Desempeño de Bases de Datos, Unidad III<br>
**Escenario:** el RFC de María García (`_id: 3`) cambió en `comercial.clientes`. Dirección pregunta quién lo cambió, cuándo y desde qué aplicación, qué valor tenía antes y si alguien cambió los privilegios de `app_ventas`.

---

## 1. Despliegue, edición y limitación

El servidor es el contenedor `dba-u3-mongo` con la imagen oficial `mongo:7`, arrancado con `--auth`, en un equipo con Windows y Docker Desktop. La versión es **MongoDB 7.0.48** y el cliente es mongosh 2.14.3. La configuración efectiva es `{ net: { bindIp: '*' }, security: { authorization: 'enabled' } }` (README y evidencia 01).

**Qué no existe en Community.** La auditoría nativa (`--auditDestination`, eventos de DDL, autenticación y autorización, y CRUD con `auditAuthorizationSuccess`) solo existe en MongoDB Enterprise y en Atlas (M10 o superior, REF-U3-04).

**Cómo lo verifiqué.** `db.adminCommand({ buildInfo: 1 }).modules` devolvió `[]` (en Enterprise incluiría `"enterprise"`); la bitácora de arranque confirma `"modules":[]` y no hay ninguna opción de auditoría en la configuración. Por eso este laboratorio trabaja con el perfilador y la bitácora de mongod, y cuando una pregunta no puede responderse, la respuesta es "No hay evidencia con esta edición".

## 2. Perfilador

- **Configuración.** El perfilador estaba apagado (nivel 0). Lo activé en la base `comercial` a nivel 2 (Actividad 3) y después a nivel 1 con el filtro `op: { $in: ["insert", "update", "remove"] }` (Actividad 4). Los cambios quedaron en la bitácora como `Profiler settings changed`, todos desde la conexión `conn14`.
- **Interpretación.** Con el nivel 2, `system.profile` registró la consulta, la actualización y la eliminación de `app_ventas@comercial`, desde 127.0.0.1 y con `app-ventas-web`, con su momento exacto (evidencia 03). Por ejemplo, el cambio del RFC a `GAMA780912XYZ` ocurrió a las 01:01:13.456 UTC.
- **Límites.** El `update` solo guarda el valor nuevo, no el anterior, y el `remove` no conserva el contenido del documento borrado. Con el filtro de la Actividad 4 solo apareció el `update`: se perdieron las lecturas.
- **Costo.** El perfilador fue diseñado para desempeño, no para seguridad. El nivel 2 consume espacio y desempeño, y el comando completo se guarda con sus filtros, que pueden contener datos personales. Además, `system.profile` es una colección limitada de 1 MB que sobrescribe lo antiguo.

## 3. Bitácora de mongod

- **Dónde se escribe.** A la salida estándar del contenedor (no hay `systemLog` en archivo); desde mongosh se lee con `getLog`, que devuelve solo los 1024 eventos más recientes.
- **Accesos** (evidencia 05). Los dos intentos fallidos aparecen como `Failed to authenticate`: `app_ventas` con contraseña incorrecta (result 18, 01:23:32 UTC) y `usuario_inexistente` (result 11, `UserNotFound`, 01:23:44 UTC), ambos desde 127.0.0.1. El cliente recibe el mismo mensaje en ambos casos, pero la bitácora los distingue. El último acceso exitoso de la aplicación fue a las 01:16:44 UTC con `app-ventas-web`. En los intentos fallidos la aplicación aparece como `mongosh 2.14.3` porque no declaré `appName`.
- **Cambios de configuración** (evidencia 06). La línea `Profiler settings changed` no incluye el usuario, pero sí la conexión (`conn14`). Correlacionándola con `Successfully authenticated` de la misma conexión (admin, 00:30:32 UTC) se concluye que lo hizo `admin`. La correlación es válida porque no hubo reinicio entre ambos eventos (un solo arranque, a las 00:27:10 UTC).

## 4. Privilegios

- **Evidencia disponible.** Ninguna directa. Tras `grantRolesToUser(app_ventas, dbAdmin)`, `system.profile` y la bitácora devolvieron `0` y `0`, aun con el perfilador en nivel 2.
- **Control compensatorio.** Las instantáneas de privilegios (`auditoria.instantaneas_privilegios`) mostraron que `app_ventas` pasó de `readWrite` (02:25:54.537 UTC) a `readWrite` + `dbAdmin` (02:29:32.767 UTC).
- **Su límite.** Detecta que cambió y qué rol se agregó, pero **no quién lo hizo ni cuándo exactamente** (solo una ventana de 3 min 38 s). `tomada_por` dice quién tomó la instantánea, no quién concedió el rol. **No equivale a una auditoría**, y quien tenga control total puede alterar las instantáneas.

## 5. Conservación

- **Riesgos observados.** Tras reiniciar el contenedor, el perfilador volvió a nivel 0 (no persiste), `bitacora().length` pasó de 453 a 81 (la memoria de `getLog` se vació) y `system.profile` conserva solo 2 documentos por su límite de 1 MB.
- **Exportación realizada** (evidencia 08). Antes del reinicio exporté `system-profile-actividad3.json` (previo a borrar `system.profile`), `system-profile.json`, `bitacora-mongod.log` (453 eventos) y `mongod-docker-logs.log`, con sus hashes SHA-256 en `hashes.sha256`, comprobados contra los archivos.
- **No aplicado.** No configuré `operationProfiling.mode` ni `systemLog` persistentes en un archivo de mongod; la guía los marca como opcionales.

## 6. Comparación

Resumen de la evidencia 09 (**Sí** = observado; **Parcial** = con limitación; **No** = sin evidencia):

| Evento | PostgreSQL (LAB-01) | MongoDB Community | Enterprise/Atlas |
|---|---|---|---|
| Acceso exitoso / fallido | Sí / Sí | Sí / Sí | Documentado, no practicado |
| Cambio de privilegios | Sí | No (Parcial con instantáneas, sin autor) | Documentado, no practicado |
| Cambio de estructura | Sí | Parcial | Documentado, no practicado |
| Modificación de datos | Sí | Sí con perfilador activo | Documentado, no practicado |
| Valor anterior | Sí (disparador) | No | No documentado; no practicado |
| Lectura de datos sensibles | Parcial (Sí con pgaudit) | Sí con nivel 2 | Documentado, no practicado |
| Cambio de configuración del registro | Sí | Parcial (sin usuario, se correlaciona) | Documentado, no practicado |

## 7. Recomendación

Para una organización que necesite auditar cambios de privilegios en MongoDB:

**Hechos verificados en este laboratorio:**
- En Community, el perfilador y la bitácora no registran `grantRolesToUser` (0 y 0).
- Las instantáneas detectan el cambio y el rol agregado, pero no al autor ni la hora exacta.
- El perfilador no persiste, está limitado a 1 MB y la memoria de `getLog` se vacía al reiniciar.

**Recomendación:** si atribuir los cambios de privilegios es un requisito, evaluar **MongoDB Enterprise o Atlas (M10 o superior)**, cuya auditoría nativa documenta eventos de autorización y de cambios de usuarios y roles. Mientras tanto, mantener las instantáneas como control compensatorio documentado como tal, con una frecuencia acorde al riesgo, con escritura restringida a un rol de auditoría distinto del DBA, exportando las instantáneas y la bitácora fuera del servidor con su hash, y con un proceso organizativo de solicitudes de cambio de privilegios que permita conciliar lo detectado con lo autorizado.

**Supuestos (no verificados aquí):** que la auditoría de Enterprise o Atlas cubre el caso (se basa en REF-U3-04, no la practiqué), que el costo de licenciar o migrar se justifica frente al riesgo, y que la frecuencia de instantáneas propuesta es suficiente para la ventana de riesgo que Dirección acepte.

---

## Preguntas de reflexión

1. **¿Por qué el perfilador no debe presentarse como un mecanismo de auditoría de seguridad?** Fue diseñado para analizar desempeño, no seguridad. No registra privilegios, no guarda valores anteriores, su nivel no persiste, su colección es de 1 MB y se sobrescribe sola, y puede apagarlo quien tenga acceso. Presentarlo como auditoría daría una falsa sensación de cobertura (incluso aprobar el laboratorio exige no hacerlo).
2. **¿Por qué el perfilador sí aporta trazabilidad aunque no sea auditoría?** Porque mientras está activo registra quién (`user@base`), desde dónde (`client`), con qué aplicación (`appName`), cuándo (`ts`) y qué comando ejecutó. Así pude atribuir el cambio del RFC de la Actividad 3 a `app_ventas` desde `app-ventas-web`.
3. **¿Qué riesgo introduce el nivel 2 al registrar filtros de consultas con datos personales?** El comando completo queda guardado en `system.profile`, incluyendo filtros (por ejemplo `ciudad: "Culiacán"`, o uno por RFC o correo), y la colección pasa a ser un depósito de datos personales sin los controles de la colección original. Además, penaliza el desempeño.
4. **¿Qué diferencia hay entre detectar un cambio y atribuirlo a alguien?** Detectar es saber que algo cambió (las instantáneas mostraron que `app_ventas` obtuvo `dbAdmin`); atribuir es saber quién, cuándo y desde dónde. Con Community pude detectar el cambio de privilegios pero no atribuirlo.
5. **¿Por qué reconocer una limitación técnica es parte del trabajo profesional del DBA?** Porque si el DBA oculta o exagera lo que un control cubre, la organización toma decisiones con una falsa seguridad. Documentar con precisión lo que no se puede demostrar ("No hay evidencia con esta edición") permite que Dirección decida si acepta el riesgo, invierte en Enterprise o implementa controles compensatorios.
