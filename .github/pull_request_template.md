## Resumen del Cambio
- **Issue / Ticket relacionado:** `Closes #<número>`
- **Qué cambia y por qué:** `<Descripción breve y objetiva>`

## Evidencia de Pruebas
- [ ] Pruebas unitarias / parametrizadas agregadas o actualizadas (valores límite y casos negativos).
- [ ] Pruebas de integración / contrato verificadas.
- [ ] Regresión / CI Quality Gate en verde.
- [ ] Evidencia adjunta (logs, capturas o reporte HTML si aplica).

## Checklist de Revisión Técnica (Code Review)
- [ ] **Requisitos y trazabilidad:** El cambio cumple exactamente los criterios de aceptación (`Given/When/Then`) sin inventar reglas.
- [ ] **Bordes y contratos:** Se validan fronteras, nulos, listas vacías y transiciones de estado prohibidas.
- [ ] **Calidad de tests:** Aserciones reales contra un oráculo independiente (sin `if` dentro de tests, sin `Thread.sleep()`, sin `any()` permisivo que oculte errores).
- [ ] **Seguridad:** Sin secretos hardcodeados, entradas validadas, autorización verificada y sin stacktraces expuestos al cliente.
- [ ] **Mantenibilidad:** Complejidad ciclomática controlada y análisis estático sin alertas nuevas sin justificar.

## Riesgos Residuales / Notas de Despliegue
- `<Declarar si algo quedó fuera de alcance o requiere migración/variables de entorno>`
