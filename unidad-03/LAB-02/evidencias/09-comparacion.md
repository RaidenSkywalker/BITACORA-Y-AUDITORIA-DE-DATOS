# Evidencia 09: Comparación de los tres escenarios

**Estudiante:** Zamora Serrano Irvin Donovan (grupo 4-3)
**Actividad:** 9, Comparar los tres escenarios
**Fuentes:** LAB-01 (PostgreSQL: bitácora, disparador y pgaudit), LAB-02 (MongoDB Community) y REF-U3-04 (auditoría nativa).

| Evento auditable | PostgreSQL (bitácora + disparador) | MongoDB Community (perfilador + bitácora) | MongoDB Enterprise/Atlas (auditoría nativa) |
|---|---|---|---|
| Acceso exitoso | **Sí** (`log_connections`: `connection authorized` con usuario, IP y aplicación) | **Sí** (`Successfully authenticated`: usuario, base, cliente y aplicación) | Documentado, no practicado |
| Acceso fallido | **Sí** (`FATAL: password authentication failed` con regla de `pg_hba.conf`) | **Sí** (`Failed to authenticate`: usuario, cliente, error y `result`; la aplicación aparece como `mongosh` si el cliente no declara `appName`) | Documentado, no practicado |
| Cambio de privilegios | **Sí** (`GRANT`/`REVOKE` con `log_statement = ddl`) | **No** en perfilador ni bitácora (0 y 0). **Parcial** solo con el control compensatorio: las instantáneas detectan *qué* cambió, no *quién* ni *cuándo exactamente* | Documentado, no practicado |
| Cambio de estructura | **Sí** (`ALTER TABLE`, `CREATE`, etc.) | **Parcial:** la bitácora registra eventos como `createCollection` (con `ctx`, sin el usuario) y no se probaron otras operaciones DDL | Documentado, no practicado (DDL) |
| Modificación de datos | **Sí** (`log_statement = mod` y disparador) | **Sí** con el perfilador activo (nivel 1 con filtro o nivel 2): `insert`, `update`, `remove` con usuario, cliente, aplicación y momento. Limitado por el tamaño de 1 MB y porque el nivel no persiste | Documentado, no practicado (CRUD requiere `auditAuthorizationSuccess: true`) |
| Valor anterior del dato | **Sí** (`valores_antes` del disparador, Parte B) | **No** (el perfilador guarda el comando con el valor nuevo, no el anterior) | No documentado en REF-U3-04 (lista operaciones, no valores previos); no practicado |
| Lectura de datos sensibles | **Parcial:** **No** con `mod`; **Sí** con pgaudit (Parte C, columnas `rfc` y `telefono`) | **Sí** con perfilador nivel 2 (se registró el `query`), con el riesgo de guardar datos personales en los filtros | Documentado, no practicado (CRUD) |
| Cambio de configuración del registro | **Sí** (`parameter ... changed to` y `ALTER SYSTEM`) | **Parcial:** `Profiler settings changed` con `ctx`, sin usuario; el autor se obtiene correlacionando con la autenticación de la misma conexión | Documentado, no practicado |

## Notas
- **Sí** = observado en los laboratorios. **Parcial** = observado con una limitación explicada. **No** = no existe evidencia con ese mecanismo.
- Ningún valor de la columna Enterprise/Atlas se practicó: es solo lo que dice la documentación.
- MongoDB Community no tiene auditoría nativa; el perfilador y las instantáneas **no son equivalentes** a ella.
