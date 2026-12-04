-- LAB-01 · Actividad 6 · Cambios de privilegios y de estructura
-- Servidor: dba-u3-pg. Sesión de administrador (log_statement = 'ddl').

REVOKE UPDATE ON clientes FROM soporte_ana;
GRANT UPDATE ON clientes TO app_ventas;
ALTER TABLE clientes ADD COLUMN segmento VARCHAR(20);

-- Rol desechable con contraseña escrita en la sentencia (solo para la demostración).
-- La contraseña real de práctica se omite aquí: <REDACTED>
CREATE ROLE rol_temporal LOGIN PASSWORD '<REDACTED>';
DROP ROLE rol_temporal;

SELECT linea FROM dba.bitacora WHERE linea LIKE '%statement:%' ORDER BY num;
