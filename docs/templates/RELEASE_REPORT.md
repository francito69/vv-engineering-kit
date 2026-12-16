# Informe Final de Verificación y Validación (Release Go / No-Go)

> Basado en la estructura de **ISO/IEC/IEEE 29119-3**.

## 1. Conclusión y Recomendación Ejecutiva
- **Versión evaluada:** `<vX.Y.Z / commit SHA>`
- **Fecha de corte:** `<YYYY-MM-DD HH:MM>`
- **Recomendación de Ingeniería / QA:** `[ ] Liberar` · `[ ] Liberar con condiciones` · `[ ] Aplazar`
- **Resumen:** `<1–2 líneas con el sustento principal de la recomendación>`
- **Autorización de Negocio / Product Owner:** `<Nombre y fecha>` *(asume explícitamente los riesgos residuales declarados en la sección 6)*.

---

## 2. Alcance y Ambiente Evaluado
- **Alcance evaluado:** `<Requisitos / épicas / módulos>`
- **Ambiente:** `<Staging / CI runner / SO / BD / dependencias simuladas vs. reales>`
- **Herramientas:** `<JUnit/Pytest, Playwright/Selenium, JMeter CLI, OWASP ZAP, etc.>`

---

## 3. Resumen de Ejecución y Métricas (con denominadores explícitos)

| Métrica | Fórmula / Numerador y Denominador | Valor | Notas |
| :--- | :--- | :---: | :--- |
| Cobertura de requisitos (ejecución) | `<Req. ejecutados / Req. aprobados>` | `<X %>` | |
| Cobertura de requisitos (conforme) | `<Req. conformes / Req. aprobados>` | `<X %>` | |
| Avance de ejecución | `<Completados / Planificados>` | `<X %>` | Bloqueados: `<N>`, Pendientes: `<M>` |
| Tasa de aprobación | `<Aprobados / Completados>` | `<X %>` | Excluye bloqueados |
| Cobertura de código (ramas/líneas) | `<JaCoCo / pytest-cov>` | `<X % / sin dato>` | No implica calidad de oráculo |
| Tasa de reapertura | `<Cerrados reabiertos / Cerrados>` | `<X %>` | Reportar absolutos si N es bajo |
| Tasa de escape | `<Defectos en producción / Total>` | `No calculable todavía` | Se mide tras ventana post-release |

---

## 4. Defectos Confirmados Abiertos
*(No incluir duplicados ni bloqueos de ambiente).*

| ID | Severidad | Prioridad | Estado | Requisito / Flujo afectado | Evidencia / Workaround |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `BUG-01` | `<Alta/Media/Baja>` | `<P1/P2/P3>` | `<Abierto>` | `<Flujo>` | `<Enlace a issue/log>` |

---

## 5. Desviaciones y Límites de Evidencia
- **Desviaciones del plan:** `<Qué cambió respecto al Test Plan>`
- **Límites de evidencia:** `<Ej. Casos bloqueados por servicio externo, pruebas de carga corridas en staging reducido, navegadores no probados>`

---

## 6. Riesgos Residuales
| Riesgo residual | Impacto potencial | Mitigación / Monitoreo en producción |
| :--- | :--- | :--- |
| `<Descripción del riesgo no cubierto>` | `<Impacto>` | `<Feature flag, alertas, rollback plan>` |
