# Evidencia 06: Correlacionar un cambio de configuración con su autor

**Estudiante:** Zamora Serrano Irvin Donovan (grupo 4-3)
**Actividad:** 6, Correlacionar un cambio de configuración con su autor

## Comandos ejecutados (sesión del DBA)
```javascript
bitacora().filter(e => e.msg === "Profiler settings changed").map(e => ({ t: e.t, ctx: e.ctx, msg: e.msg, attr: e.attr }))
bitacora().filter(e => e.ctx === "conn14" && e.msg === "Successfully authenticated").map(e => ({ t: e.t, ctx: e.ctx, user: e.attr.user, db: e.attr.db, client: e.attr.client }))
```
Capturas: [Se_dba-bitacora](../img/Actividad6/Se_dba-bitacora.png), [Se_dba-bitacora2](../img/Actividad6/Se_dba-bitacora2.png), [Se_dba-bitacora3](../img/Actividad6/Se_dba-bitacora3.png).

## Resultado en `bitacora-mongod.log`
Seis eventos `Profiler settings changed`, **todos desde `conn14`**:
| Hora (UTC) | Cambio |
|---|---|
| 00:58:05.926 | nivel 0 a 2 |
| 01:13:00.217 | nivel 2 a 0 |
| 01:13:23.461 | nivel 0 a 1 con filtro `op: { $in: [insert, remove, update] }` |
| 01:13:32.361 | nivel 1 a 1 (mismo filtro) |
| 02:26:42.377 | nivel 1 a 2 (Actividad 7) |
| 02:31:09.013 | nivel 2 a 1 con el filtro restablecido (Actividad 7) |

La línea no incluye el usuario, pero sí el contexto `conn14`. Autenticación de esa misma conexión:
```
2026-11-30T00:30:32.519Z  conn14  ACCESS  Successfully authenticated  user: admin  db: admin  client: 127.0.0.1:43084
```

## Preguntas
1. **¿Qué usuario cambió la configuración del perfilador? ¿Qué dos eventos lo demuestran?** El usuario **`admin`** (base `admin`), desde 127.0.0.1:43084. Lo demuestran dos eventos: `Profiler settings changed` con `ctx: conn14` y `Successfully authenticated` de `admin` en esa misma `conn14` a las 00:30:32.519.
2. **¿Qué condición debe cumplirse para que esta correlación sea válida?** Que el servidor **no se haya reiniciado** entre ambos eventos, porque los números de conexión (`connN`) vuelven a empezar con cada arranque y `conn14` podría ser otra conexión. En mi caso la bitácora tiene un solo `MongoDB starting` (2026-11-30 00:27:10), así que todos los eventos de `conn14` pertenecen a la misma ejecución del servidor.
3. **¿Por qué es relevante que quede registrado un cambio de configuración del propio mecanismo de registro?** Porque quien apaga o cambia el perfilador puede ocultar actividad posterior. Si el cambio queda en la bitácora, se puede detectar cuándo estuvo apagado o con filtro y quién lo hizo, por ejemplo el paso de nivel 2 a 0 a las 01:13:00. Aun así, la bitácora de Community vive en el mismo servidor y no protege contra un administrador con control total.
