# Evidencia 08: Preguntas de reflexión del LAB-03

**Estudiante:** Zamora Serrano Irvin Donovan (grupo 4-3)

1. **¿Por qué el gobierno de datos no es "burocracia" en el contexto del problema inicial de la unidad?** El problema inicial fue un RFC modificado del que nadie podía decir si el cambio era legítimo. Sin propietario no hay quien decida si un RFC puede corregirse, sin política no hay regla que se pueda incumplir y sin registro de cambios no hay manera de saber si un cambio estaba autorizado. En este laboratorio un solo folio (CAM-2026-014) bastó para distinguir un cambio autorizado de otros 20 que no lo tenían.

2. **¿Qué diferencia hay entre el propietario técnico de una tabla en PostgreSQL y el propietario del dato?** El propietario técnico (`pg_class.relowner`, aquí `postgres`) es quien tiene el objeto en el motor y puede modificarlo o borrarlo; el propietario del dato (Gerencia Comercial para `clientes`) es quien decide para qué se usa, quién accede y cuándo se corrige o elimina. El catálogo y la matriz de responsables los distinguen.

3. **¿Por qué una política sin evidencia no supera una auditoría?** Porque es solo una afirmación. Una política demuestra que se cumple con un registro concreto: la línea de bitácora con el `GRANT`, la fila de `gobierno.solicitudes_cambio`, el acta de la revisión mensual. Por eso cada política nombra su evidencia o declara que hoy no existe.

4. **¿Qué parte del expediente sería la más difícil de mantener actualizada? ¿Cómo lo resolvería?** El catálogo y la matriz de responsables, porque cambian con la organización y no con la base de datos. Lo resolvería ligándolos al registro de cambios: ningún cambio con folio se cierra sin actualizar el catálogo, y una revisión trimestral compara los usuarios reales (E2) con los autorizados.

5. **¿Qué hallazgo de mi expediente tiene mayor impacto y por qué?** H-02: la desactivación del disparador de auditoría. Quien la hizo apagó el control que da evidencia de los cambios de datos y alteró el RFC de un cliente sin que quedara en la auditoría; solo la bitácora lo delató, y la bitácora vive en el mismo servidor que el administrador controla.

6. **¿Por qué documentar una limitación es preferible a ocultarla ante una auditoría?** Porque la auditoría no la va a encontrar por mí si está bien hecha, y ocultarla destruye la confianza en todo el resto del expediente. Una limitación documentada permite que quien debe decidir (Dirección, Seguridad, el propietario) acepte el riesgo o invierta en corregirlo; una limitación oculta lo deja sin decidir y sin responsable. Por ejemplo, declarar que MongoDB Community no puede atribuir cambios de privilegios es más útil que sugerir que las instantáneas lo resuelven.