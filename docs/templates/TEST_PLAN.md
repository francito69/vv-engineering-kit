# Plan de Pruebas Basado en Riesgos (Test Plan)

- **Proyecto / Producto:** `<Nombre del sistema>`
- **Versión / Release:** `<vX.Y.Z / RC-1>`
- **Fecha:** `<YYYY-MM-DD>`
- **Responsable de V&V:** `<Nombre>`

---

## 1. Objetivo de V&V
Reducir la incertidumbre sobre `<flujos críticos / cambios del release>` para sustentar la decisión de liberación con evidencia verificable.

## 2. Alcance y Exclusiones
### Incluido
- `<Módulo / API / flujo incluido>`

### Excluido (genera riesgo residual)
| Elemento excluido | Motivo | Riesgo residual | Responsable que acepta el riesgo |
| :--- | :--- | :--- | :--- |
| `<Ej. Pruebas de resistencia (Soak 8h)>` | `<Sin ambiente dedicado>` | `<Posible fuga de memoria en uso prolongado>` | `<Product Owner / Tech Lead>` |

---

## 3. Matriz de Riesgos del Producto (RBT)
*Escala: Probabilidad (1–5) × Impacto (1–5). Priorización asistida por criterio técnico.*

| ID | Riesgo de Producto | P | I | Puntaje | Nivel | Nivel / Tipo de Prueba | Evidencia esperada |
| :--- | :--- | :-: | :-: | :-: | :---: | :--- | :--- |
| `RP-01` | `<Ej. Doble cobro ante reintento por timeout>` | 3 | 5 | 15 | Alto | Unit + Integración + E2E | `<Tests idempotencia en CI>` |
| `RP-02` | `<Ej. Cálculo erróneo en valores límite>` | 4 | 4 | 16 | Alto | Unit (BVA / Parametrizada) | `<Reporte Surefire/Pytest>` |
| `RP-03` | `<Ej. Degradación en hora pico>` | 3 | 3 | 9 | Medio | Carga (JMeter CLI) | `<Dashboard HTML p95 ≤ 500 ms>` |

---

## 4. Criterios de Control
- **Criterio de Entrada:** Versión etiquetada en Git, pipeline de compilación en verde, ambiente de pruebas disponible y datos base cargados.
- **Criterio de Suspensión:** Más del 30 % de los casos bloqueados por caída de ambiente o dependencia externa crítica no disponible.
- **Criterio de Reanudación:** Causa raíz del bloqueo resuelta + **Smoke Test** aprobado al 100 %.
- **Criterio de Salida:** 100 % de riesgos **Altos** cubiertos con evidencia, 0 defectos de severidad **Crítica** abiertos, regresión crítica en verde y riesgos residuales aceptados formalmente.
