# POL-04 — Restauración

**Estudiante:** Zamora Serrano Irvin Donovan<br> . **grupo 4-3**<br> · **Versión:** 1.0<br> · **Fecha:** 30-11-2026<br>

**Objetivo:** reducir el riesgo de que una restauración sobrescriba datos vigentes, deshabilite los controles de auditoría o borre evidencia.

**Alcance:** restauración de las bases `comercial` de PostgreSQL y MongoDB desde un respaldo, en producción.

**Regla:**
1. Una restauración en producción requiere solicitud con folio en `gobierno.solicitudes_cambio` (ambiente `produccion`), autorizada por el propietario del dato afectado, y por Seguridad de la información si afecta `auditoria` o las bitácoras.
2. Antes se prueba el respaldo en el ambiente de pruebas, y la restauración la ejecuta el DBA dentro de la ventana aprobada.
3. Al terminar se comprueba que `trg_auditoria_clientes` sigue habilitado (E3), que la configuración de registro es la vigente (E1) y que los privilegios coinciden con los aprobados (E2). No se restaura sobre `auditoria` sin autorización de Seguridad.

El procedimiento técnico se definirá en la Unidad V.

**Responsable:** autoriza el propietario del dato (y Seguridad cuando aplique); ejecuta el DBA; verifica Seguridad.

**Excepciones:** restauración urgente por pérdida de datos en producción, autorizada verbalmente por el propietario y regularizada con folio en un día hábil.

**Evidencia:** el folio de la solicitud en `gobierno.solicitudes_cambio` y las salidas de E1, E2 y E3 tomadas después de restaurar (los archivos `E1`, `E2` y `E3` del LAB-03 muestran el formato). Hoy **no existe** ningún registro de restauraciones (no se ha practicado).

**Revisión:** semestral.

**Relación con otras políticas:** POL-02 (respaldo), POL-06 (el folio y la ventana) y POL-03 (la auditoría no se destruye al restaurar).
