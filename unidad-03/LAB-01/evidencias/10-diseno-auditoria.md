# Evidencia 10: Diseño del registro de auditoría

**Estudiante:** Zamora Serrano Irvin Donovan (grupo 4-3)
**Actividad:** 10, Diseñar y crear el registro de auditoría

## Requerimiento R1
Todo cambio en `clientes` debe conservar el valor anterior, el valor nuevo, el usuario, la aplicación, la IP y el momento.

## Diseño de campos
Preguntas de Dirección: (1) ¿quién lo hizo?, (2) ¿cuándo?, (3) ¿desde qué aplicación o equipo?, (4) ¿hubo accesos fallidos antes? (la responde la bitácora), (5) ¿qué valor tenía antes?

| Campo | Tipo | ¿Qué pregunta responde? | ¿Puede ser nulo? | ¿Por qué? |
|---|---|---|---|---|
| id_evento | BIGSERIAL | Identifica y ordena cada evento | No | Llave primaria autogenerada |
| momento | TIMESTAMPTZ | 2. ¿Cuándo? | No | Todo evento ocurre en un instante; `DEFAULT now()` |
| usuario_sesion | TEXT | 1. ¿Quién? | No | Siempre hay un rol autenticado; `DEFAULT session_user` |
| usuario_efectivo | TEXT | 1. ¿Quién? (complemento) | No | Dentro de `SECURITY DEFINER` es el dueño de la función; `DEFAULT current_user` |
| aplicacion | TEXT | 3. ¿Desde qué aplicación? | Sí | El cliente puede no declarar `application_name` |
| ip_cliente | INET | 3. ¿Desde qué equipo? | Sí | Por socket local no hay IP |
| operacion | TEXT | Qué ocurrió (INSERT, UPDATE, DELETE) | No | Siempre hay una operación |
| id_cliente | BIGINT | Qué registro se tocó | Sí en el diseño | El disparador siempre lo llena, pero la tabla no lo exige |
| valores_antes | JSONB | 5. ¿Qué valor tenía antes? | Sí | En un INSERT no existía valor anterior |
| valores_despues | JSONB | El valor nuevo | Sí | En un DELETE no hay valor nuevo |

## Comandos ejecutados
```sql
CREATE SCHEMA auditoria;
REVOKE ALL ON SCHEMA auditoria FROM PUBLIC;
CREATE TABLE auditoria.cambios_clientes ( ... );   -- definición completa en sql/04-esquema-auditoria.sql
```
Verificación: `\d auditoria.cambios_clientes` muestra las 10 columnas, y `\dn+ auditoria` muestra `postgres=UC/postgres` sin entrada de PUBLIC.

Capturas: [schema-auditoria](../img/Parte%20B/Actividad10/schema-auditoria.png), [tabla-c_clientes](../img/Parte%20B/Actividad10/tabla-c_clientes.png), [verificar-schema](../img/Parte%20B/Actividad10/verificar-schema.png), [auditoria-c_clientes](../img/Parte%20B/Actividad10/auditoria-c_clientes.png).

## Preguntas
1. **¿Por qué `momento` usa `TIMESTAMPTZ` y no `TIMESTAMP`?** `TIMESTAMPTZ` guarda un instante absoluto que se muestra correctamente sin importar la zona de quien consulte. Con `TIMESTAMP` se guardaría una hora sin zona, que se presta a ambigüedades al reconstruir una cronología, justo el problema de UTC frente a hora local que vi en la Actividad 1.
2. **¿Por qué se guarda el registro completo en `JSONB`?** Porque no hay que saber de antemano qué columna van a modificar, permite restaurar el registro completo y conserva el estado aunque `clientes` cambie de estructura después (por ejemplo, ya agregué la columna `segmento`).
3. **La auditoría también contendrá RFC. ¿Qué implica para su clasificación y acceso?** Es una copia de datos personales, así que debe clasificarse al menos al mismo nivel de sensibilidad que `clientes`. Por eso va en un esquema aparte, sin acceso para PUBLIC, con acceso solo para quien audita y con una política de retención definida.
