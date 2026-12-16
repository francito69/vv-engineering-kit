# V&V Engineering Kit — Software Quality, Testing & Performance Playbook

[![CI Quality Gate](https://github.com/francito69/vv-engineering-kit/actions/workflows/ci-quality-gate.yml/badge.svg)](https://github.com/francito69/vv-engineering-kit/actions/workflows/ci-quality-gate.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](./LICENSE)

Kit profesional y repositorio plantilla (*GitHub Template Repository*) para aplicar **Verificación y Validación de Software (V&V)**, **Quality Gates en CI/CD** y **Pruebas de Rendimiento con Apache JMeter** desde el día uno en cualquier proyecto de software.

---

## Qué incluye este repositorio

| Carpeta / Archivo | Propósito |
| :--- | :--- |
| [docs/PLAYBOOK_VV_PROFESIONAL.md](./docs/PLAYBOOK_VV_PROFESIONAL.md) | Playbook integral de V&V (14 módulos): RBT, ISO/IEC/IEEE 29148 & 29119, revisiones técnicas, caja negra/blanca, TDD, dobles de prueba, BDD/Gherkin/Cucumber, E2E con Page Object Model, CI/CD, seguridad OWASP ZAP, métricas e informes de release. |
| [docs/GUIA_COMPLETA_JMETER.md](./docs/GUIA_COMPLETA_JMETER.md) | Guía profesional completa de los **25 capítulos** del Manual Oficial de Apache JMeter (CLI Non-GUI, Scoping Rules, protocolos Web/JDBC/JMS/REST/SOAP, Kotlin/Java DSL, pruebas distribuidas RMI/SSL, Dashboard APDEX, InfluxDB+Grafana, JSR223/Groovy, Component/Properties/Functions Reference, Regex y cURL). |
| [docs/templates/TEST_PLAN.md](./docs/templates/TEST_PLAN.md) | Plantilla ligera de Plan de Pruebas Basado en Riesgos (`P × I`), alcance, exclusiones, riesgos residuales y criterios de entrada/salida. |
| [docs/templates/RELEASE_REPORT.md](./docs/templates/RELEASE_REPORT.md) | Plantilla de Informe Final de V&V / Release Go-No-Go (ISO/IEC/IEEE 29119-3) con métricas con denominadores explícitos y límites de evidencia. |
| [.github/pull_request_template.md](./.github/pull_request_template.md) | Checklist técnica de Code Review enfocada en bordes, contratos, seguridad y calidad de aserciones. |
| [.github/ISSUE_TEMPLATE/bug_report.md](./.github/ISSUE_TEMPLATE/bug_report.md) | Plantilla reproducible de reporte de defectos (Severidad vs. Prioridad, versión, pasos y evidencia). |
| [.github/workflows/ci-quality-gate.yml](./.github/workflows/ci-quality-gate.yml) | Workflow de GitHub Actions que valida la integridad del kit, enlaces internos y reglas de higiene en cada `push` y `pull_request`. |
| [perf/run-jmeter.ps1](./perf/run-jmeter.ps1) / [perf/run-jmeter.sh](./perf/run-jmeter.sh) | Scripts listos para ejecutar pruebas de carga de Apache JMeter en modo **CLI (Non-GUI)** con generación automática del **Dashboard HTML (APDEX/p95)**. |

---

## Cómo usar este kit

### 1. En un proyecto nuevo (GitHub Template)
1. Haz clic en **"Use this template"** → **"Create a new repository"** en GitHub.
2. Adapta `.github/workflows/ci-quality-gate.yml` a tu stack (`Maven`, `Pytest`, `Vitest/Playwright`, etc.).
3. Completa `docs/templates/TEST_PLAN.md` antes del primer sprint o release.

### 2. En un proyecto existente
Copia únicamente las carpetas que necesites (`.github/`, `docs/templates/`, `perf/`) a la raíz de tu repositorio.

### 3. Ejecutar pruebas de carga con Apache JMeter (CLI)
```powershell
# Windows (PowerShell)
.\perf\run-jmeter.ps1 -TestPlan .\perf\mi_plan.jmx -HostName "staging.miapp.com" -Threads 50 -Loops 20
```

```bash
# Linux / macOS
./perf/run-jmeter.sh perf/mi_plan.jmx staging.miapp.com 50 20
```

---

## Principios de Ingeniería de Calidad

1. **Evidencia, no confianza informal:** Pasar pruebas o alcanzar 100 % de cobertura nunca demuestra ausencia de defectos; aporta evidencia acotada por casos, oráculo y ambiente.
2. **Métricas honestas:** Todo indicador se reporta con versión, alcance, numerador y denominador. Si un dato no existe aún, se declara *"no calculable todavía"*, nunca `0 %`.
3. **Nunca fabricar un verde:** No debilitar ni eliminar aserciones para que el pipeline pase.
4. **Recomendar ≠ Autorizar:** Ingeniería/QA presenta evidencia y recomienda (*liberar*, *liberar con condiciones* o *aplazar*); Negocio autoriza asumiendo explícitamente los riesgos residuales.

---

## Licencia

Distribuido bajo licencia [MIT](./LICENSE).
