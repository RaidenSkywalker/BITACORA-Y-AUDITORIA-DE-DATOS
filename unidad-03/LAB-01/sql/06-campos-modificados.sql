-- LAB-01 · Actividad 12 · Qué campo cambió entre valores_antes y valores_despues
-- Servidor: dba-u3-pg. Sesión de administrador.

SELECT id_evento, momento, usuario_sesion, usuario_efectivo, aplicacion, ip_cliente, operacion, id_cliente
FROM auditoria.cambios_clientes ORDER BY id_evento;

SELECT a.id_evento, a.momento, a.usuario_sesion, a.ip_cliente,
       d.key AS campo,
       a.valores_antes ->> d.key AS antes,
       d.value #>> '{}' AS despues
FROM auditoria.cambios_clientes a CROSS JOIN LATERAL jsonb_each(a.valores_despues) d
WHERE a.operacion = 'UPDATE' AND a.valores_antes -> d.key IS DISTINCT FROM d.value
ORDER BY a.id_evento;

-- Restauración del valor anterior (solo documentada, NO ejecutada para no alterar la auditoría):
-- UPDATE clientes SET rfc = 'GAMA780912XYZ' WHERE id = 3;
