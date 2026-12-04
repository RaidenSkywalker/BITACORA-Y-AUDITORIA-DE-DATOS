# Evidencia 01: Edición de MongoDB y limitación de auditoría

**Estudiante:** Zamora Serrano Irvin Donovan (grupo 4-3)
**Actividad:** 1, Lo que no existe en esta edición
**Servidor:** contenedor `dba-u3-mongo` (imagen oficial `mongo:7`, arrancado con `--auth`)

## Comandos ejecutados (sesión del DBA)
```javascript
db.version()
db.adminCommand({ buildInfo: 1 }).modules
db.serverCmdLineOpts().parsed
```

## Resultado obtenido
```
7.0.48
[]
{ net: { bindIp: '*' }, security: { authorization: 'enabled' } }
```
Lo confirma la propia bitácora de arranque de mongod (`mongod-docker-logs.log`): `"version":"7.0.48"`, `"modules":[]`, sistema Ubuntu 22.04 y `Options set by command line: {"net":{"bindIp":"*"},"security":{"authorization":"enabled"}}`.

Capturas: [build_info](../img/Actividad1/build_info.png), [no-existe](../img/Actividad1/no-existe.png), [bitacora](../img/Actividad1/bitacora.png).

## Preguntas
1. **¿Qué edición uso y qué lo demuestra?** MongoDB 7.0.48 **Community**. La evidencia es `modules: []`: en Enterprise el arreglo incluiría `"enterprise"`. El servidor tampoco tiene configurada ninguna opción de auditoría (`--auditDestination` es de Enterprise), y la imagen usada es la oficial `mongo:7`.
2. **¿A dónde escribe mi servidor su bitácora y cómo lo sé?** A la **salida estándar** del proceso, que Docker conserva y se lee con `docker logs`. Lo sé porque `serverCmdLineOpts().parsed` no incluye ninguna sección `systemLog` (ni `path` ni `destination: file`). Desde mongosh solo se ven los 1024 eventos más recientes con `getLog`.
3. **Según REF-U3-04, ¿qué cuatro categorías registraría la auditoría nativa?** Cambios de esquema (DDL); eventos de conjuntos de réplicas y clústeres fragmentados; autenticación y autorización; y operaciones CRUD (requiere `auditAuthorizationSuccess: true`).
4. **¿Qué debe evaluar una organización antes de licenciar Enterprise o migrar a Atlas solo para obtener auditoría?** El costo de la licencia o del clúster (la auditoría en Atlas exige M10 o superior), el esfuerzo y riesgo de migrar, qué eventos necesita realmente auditar, el costo en desempeño y almacenamiento de registrar CRUD, quién custodiará y conservará los registros, y si un control compensatorio (como las instantáneas de privilegios) cubre el riesgo a un costo menor.

**Conclusión de la actividad:** la auditoría nativa de MongoDB **no existe** en Community. Este laboratorio trabaja con el perfilador y la bitácora de mongod, y no los presenta como equivalentes a ella.
