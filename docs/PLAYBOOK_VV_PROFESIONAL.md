# Playbook Profesional de Verificación y Validación de Software (V&V + Apache JMeter)

> **Propósito:** Guía técnica integral de Verificación y Validación de Software (V&V) e Ingeniería de Calidad junto con el **Manual Oficial de Apache JMeter**, traducida directamente a prácticas, patrones, herramientas y entregables aplicables en proyectos de software y entornos laborales reales.

---

## 0. Principios Transversales de Ingeniería de Calidad

Antes de entrar a cada disciplina, hay **4 reglas de oro** que atraviesan toda la ingeniería de calidad y distinguen a un desarrollador junior de un ingeniero sólido:

1. **Evidencia, no confianza informal:** Pasar pruebas, tener 100 % de cobertura o ver 0 alertas en un escáner de seguridad **nunca demuestra ausencia de defectos**; solo aporta evidencia acotada por tus casos, tu oráculo, tu ambiente y lo que observaste.
2. **Nunca fabricar ni inventar datos:** Si un requisito es ambiguo, se consulta al stakeholder/PO. Si falta un dato para una métrica (ej. tasa de escape antes de salir a producción), se reporta **"no calculable todavía"** o **"no disponible"**, jamás `0 %`.
3. **Nunca "fabricar un verde":** No borres ni debilites una aserción para que el pipeline pase en verde; si el sistema no cumple un criterio acordado, se documenta la brecha.
4. **Recomendar ≠ Autorizar:** Ingeniería/QA aporta evidencia y **recomienda** (*liberar*, *liberar con condiciones* o *aplazar*); Negocio/Product Owner **autoriza** la salida asumiendo explícitamente los **riesgos residuales**.

---

## Mapa del Ciclo de Vida Laboral (Dónde encaja cada semana)

| Fase en el Trabajo | Módulos | Qué implementas en tu equipo |
| :--- | :--- | :--- |
| **1. Cultura, Riesgos y Planificación** | M01, M02 | Post-mortems sin culpa, Testing Basado en Riesgos (RBT), Definition of Ready/Done (criterios de entrada/salida). |
| **2. Refinamiento y Diseño** | M03, M04 | Criterios de calidad en User Stories/PRDs, trazabilidad Jira↔Git↔Tests, Code Reviews / PR Checklists + Linters. |
| **3. Diseño de Casos y Pruebas Unitarias** | M05, M06, M07 | Caja negra (EP, BVA, Tablas de Decisión, Estados), Caja blanca (ramas, complejidad ciclomática, contratos) y JUnit/Pytest/Vitest + TDD. |
| **4. Integración y Aceptación (BDD)** | M08, M09, M10 | Dobles de prueba (Mockito/unittest.mock), pruebas de integración, cobertura (JaCoCo/Coverage.py), Gherkin + Cucumber. |
| **5. E2E Web y CI/CD** | M11, M12 | Selenium/Playwright con Page Object Model y esperas explícitas; Regresión, Smoke Tests y GitHub Actions. |
| **6. No Funcionales y Release** | M13, M14 + JMeter | Pruebas de carga/estrés/picos con Apache JMeter (CLI), seguridad con OWASP ZAP, gestión de bugs, métricas y Release Sign-off. |

---

## Bloque I — Fundamentos, Requisitos, Revisiones y Pruebas Base

### Módulo 01 · Fundamentos de V&V y Cadena Causal de Fallas

#### Fundamentos técnicos clave
- **Verificación vs. Validación:**
  - *Verificación:* ¿Construimos el producto correctamente según la especificación? (conformidad técnica).
  - *Validación:* ¿Construimos el producto correcto para la necesidad real del usuario? (adecuación al negocio).
- **Cadena causal de 5 niveles (hechos vs. hipótesis):**
  1. **Error** (humano — *hipótesis* si no hay evidencia).
  2. **Defecto** (bug en código/requisito; puede permanecer *latente*).
  3. **Falla** (comportamiento incorrecto en ejecución).
  4. **Incidente** (reporte e impacto observado en usuarios/negocio).
  5. **Escape** (qué barrera de V&V falló en detectarlo antes de producción).
- **Los 7 Principios ISTQB:** (1) Pruebas muestran presencia de defectos, no ausencia; (2) Exhaustividad es imposible ($5^{10} = 9.7\text{M}$ combinaciones); (3) Pruebas tempranas (Shift-Left); (4) Agrupación de defectos (Pareto: pocos módulos concentran la mayoría); (5) Paradoja del pesticida (renovar casos); (6) Dependencia del contexto; (7) Falacia de ausencia de errores.
- **Modelo V e Independencia:** Cada fase de definición prepara su prueba correspondiente. A mayor independencia (Autor → Par → QA dedicado), mayor objetividad pero mayor costo de coordinación.

#### Cómo aplicarlo en tus proyectos y trabajo
- **Post-mortems profesionales (Blameless Post-Mortem):** Cuando ocurra un bug en producción (ej. un doble cobro por falta de idempotencia o un error de frontera `>=` vs `>`), redacta el reporte separando **hechos verificados** (logs, commit, código) de **hipótesis**, y cierra siempre respondiendo al **Escape**: *¿qué prueba automatizada vamos a agregar para que esto nunca vuelva a escapar?*
- **Shift-Left:** Revisa los tickets/historias antes de escribir la primera línea de código; corregir un malentendido en refinamiento cuesta 10×–100× menos que en producción.
- **Renueva tu suite (Paradoja del pesticida):** Cada vez que aparezca un bug en producción o cambie una regla de negocio, añade nuevos datos y escenarios de frontera a tu suite.

---

### Módulo 02 · Estrategia, Planificación y Pruebas Basadas en Riesgos (RBT)

#### Fundamentos técnicos clave
- **Riesgo de Producto vs. Riesgo de Proyecto:**
  - *Producto:* fallas del software (doble cobro, fuga de datos, cálculo erróneo) → define **qué probar primero**.
  - *Proyecto:* falta de tiempo, ambiente inestable, falta de QA → define **restricciones del plan**.
- **Priorización RBT:** $\text{Prioridad} = \text{Probabilidad (1–5)} \times \text{Impacto (1–5)}$ (usada con criterio técnico, nunca de forma ciega).
- **Alcance y Riesgo Residual:** Todo lo que declares **excluido** genera un **riesgo residual** que debe ser aceptado explícitamente por el responsable del negocio.
- **4 Criterios de Control:**
  - **Entrada:** requisitos mínimos para empezar a probar (build etiquetado, ambiente arriba, datos cargados).
  - **Suspensión:** cuándo parar para no quemar tiempo (ej. >30 % bloqueado por caída de pasarela/BD).
  - **Reanudación:** causa corregida + **Smoke Test** aprobado.
  - **Salida:** evidencia suficiente (riesgos altos cubiertos, 0 bugs críticos abiertos; nunca "cero defectos").

#### Cómo aplicarlo en tus proyectos y trabajo
- **Test Plan ligero de 1 página por release/sprint:** Antes de un lanzamiento importante, escribe en tu repo (`docs/test-plan.md` o Confluence): (1) Top 5 riesgos de producto ordenados por `P × I`, (2) qué niveles cubren cada riesgo (unit/integration/E2E), (3) qué queda **fuera de alcance** y quién acepta ese riesgo, y (4) tus criterios de salida (Go/No-Go).
- **Aplica Testing Basado en Riesgos cuando falte tiempo:** En la vida real casi nunca hay tiempo para probar todo. Dedica el 80 % de tu esfuerzo de testing a los flujos con mayor impacto financiero, legal o de datos (pagos, autenticación, cálculos críticos, permisos).

---

### Módulo 03 · Verificación de Requisitos y Trazabilidad

#### Fundamentos técnicos clave
- **Los 7 Criterios de un buen requisito (ISO/IEC/IEEE 29148):**
  1. *Correcto* (fiel a la fuente/regla de negocio).
  2. *Completo* (sin huecos: % exactos, redondeos, bordes).
  3. *Consistente* (sin contradicciones entre requisitos).
  4. *Factible* (técnica y económicamente viable).
  5. *Verificable* (medible objetivamente: nunca *"rápido"* o *"siempre disponible"*, sino *"p95 ≤ 2 s"* y *"99.5 % disponibilidad"*).
  6. *No ambiguo* (una única interpretación).
  7. *Trazable* (hacia atrás a su fuente y hacia adelante a código y pruebas).
- **Trazabilidad Bidireccional y Análisis de Impacto:** Permite saber al instante qué módulos, endpoints y pruebas se ven afectados si negocio cambia una regla (ej. subir límite de 20 kg a 25 kg).
- **Validación Temprana:** Prototipos desechables (Figma/HTML para validar UX sin convertirlos en código productivo) y simulaciones de carga antes de construir arquitecturas costosas.

#### Cómo aplicarlo en tus proyectos y trabajo
- **Audita los tickets de Jira/Linear/GitHub Issues antes de programar:** Si un ticket dice *"el reporte debe cargar rápido"* o *"aplicar descuento a clientes VIP"*, devuélvelo con preguntas concretas: *¿cuántos ms máximo?, ¿qué % exacto de descuento?, ¿cómo se redondea?, ¿qué pasa en el valor límite?*
- **Trazabilidad automática en Git:** Usa el ID del ticket/requisito en ramas, commits y nombres de tests (ej. `feat(REQ-02): validar peso limite 20kg`, `@DisplayName("REQ-02: acepta 20.0 kg")`). Así logras trazabilidad bidireccional sin llenar excels manuales.
- **Análisis de impacto en cambios:** Antes de tocar una regla de negocio compartida, busca todas sus referencias en código y tests para listar qué debes *Cambiar*, *Revisar* o dejar *Sin cambio*.

---

### Módulo 04 · Revisiones Técnicas, Inspecciones y Análisis Estático

#### Fundamentos técnicos clave
- **Verificación Estática vs. Dinámica:** Revisar requisitos, diagramas y código **sin ejecutar** encuentra defectos de diseño, omisiones y contradicciones antes de correr un solo test.
- **Hallazgo ≠ Defecto:** Un hallazgo es una observación registrada (*Confirmado / Descartado / Pendiente / Duplicado*); solo pasa a defecto cuando se confirma contra un criterio/requisito.
- **Modalidades:** Informal → Walkthrough (guiada por autor) → **Revisión técnica** (pares técnicos con criterios) → **Inspección** (formal con roles: Autor, Moderador, Revisor, Registrador).
- **Análisis Estático Automatizado:** Herramientas como **SpotBugs**, **PMD** y **Checkstyle** (Java) detectan patrones peligrosos y estilo automáticamente, pero generan **falsos positivos** y no reemplazan el criterio humano sobre la lógica de negocio.

#### Cómo aplicarlo en tus proyectos y trabajo
- **Pull Request (PR) Reviews estructurados:** Crea un `.github/pull_request_template.md` con una checklist concreta: *¿maneja bordes/nulos?, ¿hay pruebas de casos negativos?, ¿excepciones con mensajes claros?, ¿cumple el contrato de API?, ¿sin secrets hardcodeados?*
- **Automatiza lo mecánico para que el humano revise lo importante:** Configura linters/analizadores estáticos en pre-commit y CI:
  - Java: **Checkstyle + SpotBugs + SonarQube**.
  - Python: **Ruff + Mypy + Bandit**.
  - JS/TS: **ESLint + TypeScript strict + SonarQube**.
- **Cultura de revisión:** Revisa el código, nunca a la persona; cada comentario debe señalar ubicación exacta, criterio incumplido y consecuencia técnica.

---

### Módulo 05 · Diseño de Pruebas de Caja Negra (Basado en Especificaciones)

#### Fundamentos técnicos clave
- **Oráculo independiente:** El resultado esperado debe salir del requisito/regla de negocio, **nunca** copiando lo que imprime tu propio código (comparación circular).
- **Regla de pruebas negativas:** Probar **una sola condición inválida por caso** manteniendo el resto válido para no enmascarar qué validación falló.
- **4 Técnicas Fundamentales:**
  1. **Partición de Equivalencia (EP):** Dividir entradas en clases válidas e inválidas disjuntas.
  2. **Análisis de Valores Límite (BVA):** Probar fronteras y vecinos según la **precisión operativa** (esquema de 2 valores: `0, 0.1, 20, 20.1`; esquema de 3 valores: `-0.1, 0, 0.1` y `19.9, 20, 20.1`).
  3. **Tablas de Decisión:** Para reglas con múltiples condiciones combinadas ($2^n$ reglas reducibles con *"—"* / *don't care*).
  4. **Transición de Estados:** Para entidades con ciclo de vida (`CREADO → CONFIRMADO → PAGADO / CANCELADO`), probando obligatoriamente **transiciones prohibidas** (ej. pagar un pedido ya pagado o cancelar uno entregado).

#### Cómo aplicarlo en tus proyectos y trabajo
- **Diseña tus tests ANTES de mirar la implementación:** Cuando implementes un endpoint, formulario o regla de negocio:
  - Para rangos numéricos/fechas/longitudes → aplica siempre **EP + BVA**.
  - Para reglas de permisos, descuentos, impuestos o validaciones combinadas → arma una **Tabla de Decisión** en comentarios o docs y convierte cada columna en un caso parametrizado.
  - Para pedidos, tickets, reservas, pagos o suscripciones → dibuja la **Máquina de Estados** y escribe tests explícitos para cada transición **ilegal** (ahí viven los bugs más caros en producción, como cobros duplicados).

---

### Módulo 06 · Pruebas Estructurales (Caja Blanca) y Pruebas de Corrección

#### Fundamentos técnicos clave
- **Criterios de cobertura estructural:**
  - *Sentencias:* 100 % no garantiza probar ambas ramas (V/F) de un `if`.
  - *Decisiones/Ramas:* obliga a que cada decisión evalúe a `true` y `false`.
  - *Condiciones:* cada término atómico en `&&`/`||` toma V y F (cuidado con el cortocircuito).
- **Complejidad Ciclomática $V(G)$:** $V(G) = E - N + 2$ (o $\text{decisiones} + 1$ en código estructurado). Indica el número de caminos independientes mínimos y mide qué tan complejo/riesgoso es un método.
- **Diseño por Contrato e Invariantes:**
  - *Precondición* (qué exige la función), *Postcondición* (qué garantiza al terminar normalmente), *Invariante de clase* (propiedad siempre válida del objeto, ej. validado en constructor con campos inmutables `final`) e *Invariante de bucle* + terminación (*corrección total*).
- **Excepciones vs. `assert`:** En Java, `assert` está deshabilitado por defecto (requiere `-ea`). Usa **excepciones** (`IllegalArgumentException`) para validar entradas externas/reglas de negocio, y `assert` solo para invariantes internos imposibles.

#### Cómo aplicarlo en tus proyectos y trabajo
- **Controla la Complejidad Ciclomática en tu código:** Si una función tiene $V(G) > 10$, es señal de alerta: refactorízala en funciones más pequeñas. Menos ramas = menos bugs y menos tests necesarios.
- **Complementa Caja Negra con Caja Blanca:** Primero diseña tus casos desde los requisitos (M05); luego revisa cobertura de ramas para detectar `else` olvidados, código muerto/inalcanzable o condiciones compuestas no ejercitadas.
- **Aplica Diseño por Contrato (Value Objects):** Valida invariantes en el constructor de tus entidades/DTOs (ej. `Pydantic` en Python, `Zod` en TypeScript, `record` con constructor compacto en Java) para hacer **imposibles los estados inválidos** en el resto del sistema.

---

### Módulo 07 · Pruebas Unitarias Automatizadas (JUnit 5) y TDD

#### Fundamentos técnicos clave
- **Propiedades FIRST de una buena prueba unitaria:** **Rápida**, **Aislada** (sin BD/red/disco), **Repetible/Determinista** (controlar reloj `Clock`, azar, archivos) e **Independiente** (sin estado `static` compartido).
- **Patrón AAA:** `Arrange` (preparar) → `Act` (ejecutar) → `Assert` (verificar contra oráculo).
- **JUnit 5 + Maven Surefire:** `@Test`, `@BeforeEach` / `@AfterEach` (fixtures limpios), `@ParameterizedTest` con `@CsvSource` y `@ValueSource`, `assertEquals(exp, obs, delta)` para flotantes, `assertThrows` verificando tipo y mensaje, `assertAll`. **Regla:** separar casos normales y de error en métodos distintos (nunca meter `if` dentro de un test).
- **TDD (Test-Driven Development):** Ciclo **Rojo** (test falla) → **Verde** (código mínimo) → **Refactor** (limpiar manteniendo todo en verde).

#### Cómo aplicarlo en tus proyectos y trabajo
- **Estandariza pruebas parametrizadas:** En vez de copiar y pegar 10 tests casi iguales, usa `@ParameterizedTest` (Java), `@pytest.mark.parametrize` (Python) o `it.each` (Jest/Vitest) alimentados con tu tabla de valores límite (M05).
- **Elimina el determinismo roto:** Nunca llames directamente a `LocalDate.now()` / `Date.now()` dentro de lógica de negocio testeable; inyecta un `Clock` o proveedor de fecha para que tus tests pasen hoy y dentro de 5 años.
- **Usa TDD donde más paga:** En reglas de negocio complejas, algoritmos de cálculo, parsers y corrección de bugs (reproduce primero el bug con un test en Rojo, arréglalo hasta Verde y deja ese test como escudo de regresión permanente).

---

## Bloque II — Integración, BDD, E2E, CI/CD, Atributos No Funcionales y Gestión

### Módulo 08 · Dobles de Prueba, Pruebas de Integración, Mockito y JaCoCo

#### Fundamentos técnicos clave
- **Unitaria vs. Integración:** No la define la librería (`JUnit`), sino el **alcance**: unitaria aísla 1 componente con dobles; integración valida la **colaboración real entre ≥ 2 componentes** (interfaces, contratos, `Optional` vs `null`, unidades de medida, orden de operaciones).
- **Estrategias de Integración:** Big Bang (evitar) vs. Incremental (Top-Down con stubs, Bottom-Up con drivers, o basada en funcionalidades/vertical slice).
- **Los 5 Dobles de Prueba:**
  1. **Dummy:** Rellena un parámetro obligatorio sin usarse.
  2. **Stub:** Devuelve respuestas predefinidas (`when(...).thenReturn(...)`).
  3. **Fake:** Implementación funcional simplificada (ej. `RepositorioEnMemoria` con `Map` en lugar de Postgres).
  4. **Spy:** Registra llamadas/argumentos recibidos para inspeccionarlos.
  5. **Mock:** Verifica expectativas de interacción (`verify(..., times(1))` / `never()`).
- **Trampas críticas:**
  - *Stubbing permisivo* (`anyString()`) oculta bugs reales de integración (como pasar `pedidoId` en vez de `sku`).
  - *Sobre-verificación:* hacer `verify()` de cada llamada interna acopla el test a la implementación y lo vuelve frágil; prioriza verificar **estado/resultado observable** y usa `verify` solo cuando la interacción es parte del contrato (ej. enviar notificación o no cobrar dos veces).
- **JaCoCo:** Mide cobertura de líneas y ramas (`mvn verify` → `target/site/jacoco/index.html`), pero **mide ejecución, no calidad de aserciones**.

#### Cómo aplicarlo en tus proyectos y trabajo
- **Prefiere Fakes y pruebas de integración reales sobre mocks excesivos:** Para repositorios/BD usa repositorios en memoria (Fakes) en unitarias y **Testcontainers** (Docker con Postgres/Redis real) en integración; deja **Mocks** para integraciones externas costosas o con efectos secundarios (pasarelas de pago, envío de emails, APIs de terceros).
- **Evita `any()` indiscriminado en tus mocks:** Verifica los argumentos exactos que se pasan a la dependencia crítica (ej. el monto exacto enviado a Stripe o el SKU enviado a Inventario).
- **Usa cobertura como radar, no como meta ciega:** Configura JaCoCo / `pytest-cov` / Istanbul en tu repo para detectar ramas críticas no probadas en módulos de negocio, pero revisa siempre la calidad de los `assert` en Code Review.

---

### Módulo 09 · Validación, Criterios de Aceptación, BDD y Gherkin

#### Fundamentos técnicos clave
- **Jerarquía de trazabilidad:** `Necesidad → Requisito / Historia de Usuario → Criterio de Aceptación → Ejemplo concreto → Caso de Prueba`.
- **Anatomía de un Criterio de Aceptación:** Situación + Acción + Resultado observable + Restricción (qué **no** debe pasar). Cubrir siempre criterios **positivos**, **negativos** y **de calidad**.
- **BDD (3 momentos):** 1) **Conversar** (Negocio + Dev + QA: *Three Amigos*) → 2) **Formular** (Gherkin legible) → 3) **Automatizar** (M10). *BDD es una práctica de comunicación, no solo una herramienta.*
- **Gherkin limpio:** `Feature`, `Rule`, `Background`, `Scenario`, `Given / When / Then / And / But`, `Scenario Outline + Examples`, `Data Table`. Escrito en **lenguaje de dominio/negocio**, jamás con detalles de UI ni de código (`click botón`, `mockRepo`).

#### Cómo aplicarlo en tus proyectos y trabajo
- **Estándar en tus User Stories:** Exige que toda historia importante tenga al menos 2–3 escenarios en formato `Given / When / Then` (1 flujo feliz + 1–2 casos borde/rechazo) antes de pasar a *In Progress*.
- **Sesiones "Three Amigos" de 15 minutos:** Antes de implementar una feature compleja, junta a Product/Cliente + Dev + QA para escribir juntos 3 ejemplos concretos con números reales. Eso elimina el 80 % del retrabajo por malentendidos.
- **Usa `Scenario Outline` + `Examples`:** Convierte las tablas de decisión y límites de negocio en tablas Gherkin que el propio cliente pueda leer y validar.

---

### Módulo 10 · Automatización de Aceptación con Cucumber-JVM

#### Fundamentos técnicos clave
- **Arquitectura de 4 piezas:** `.feature` + *Step Definitions* (`@Dado/@Cuando/@Entonces` con Cucumber Expressions `{string}`, `{int}`, `{double}`) + SUT + Ejecutor (`@Suite` en JUnit Platform).
- **Separación estricta:** `@Dado` solo prepara estado; `@Cuando` ejecuta 1 sola acción; `@Entonces` concentra las aserciones.
- **Aislamiento y Hooks:** `@Before` / `@After` limpian estado por escenario (nunca `static` mutable compartido; no esconder datos clave del negocio en `@Before`).
- **Estados de Cucumber:** `Passed`, `Failed`, `Skipped`, `Undefined` (falta método), `Ambiguous` (dos métodos empatan la misma frase).
- **Documentación viva:** Reportes HTML/JSON (`target/cucumber-report.html`) trazables a requisitos.

#### Cómo aplicarlo en tus proyectos y trabajo
- **Dónde sí y dónde no usar Cucumber/BDD automatizado:** Úsalo en flujos de negocio de alto valor donde negocio/QA necesitan leer la especificación ejecutable como **documentación viva** (Java: Cucumber-JVM, Python: `pytest-bdd` / Behave, JS/TS: `@cucumber/cucumber`). No lo uses para lógica técnica interna de bajo nivel (ahí JUnit/Pytest puro es más rápido y barato de mantener).
- **Conecta Cucumber al dominio/API primero:** Ejecutar escenarios BDD contra el servicio de dominio o API REST es 10× más rápido y estable que pasarlos todos por el navegador.

---

### Módulo 11 · Pruebas Web E2E con Selenium WebDriver y Page Object Model

#### Fundamentos técnicos clave
- **DOM vs. HTML:** Selenium interactúa con el DOM vivo del navegador, no con píxeles.
- **Jerarquía de localizadores:** `By.id` → `By.name` → `By.cssSelector` → `By.xpath` relativo (nunca XPath absolutos frágiles).
- **Sincronización profesional:**
  - Prohibido `Thread.sleep()`.
  - No mezclar espera implícita con explícita (dejar implícita en `0`).
  - Usar siempre **esperas explícitas** (`WebDriverWait` + `ExpectedConditions`) sobre condiciones observables del DOM.
- **Ciclo de vida y evidencias:** Abrir sesión limpia por test, cerrar siempre con `driver.quit()` en `@AfterEach`, soportar **modo Headless** (`--headless=new`) para CI y capturar screenshots automáticos ante fallas.
- **Page Object Model (POM):** Encapsula localizadores, acciones y esperas en clases de página. **Regla de oro:** El Page Object **nunca contiene aserciones de negocio**; las aserciones viven en la clase de test.
- **Flaky vs. Frágil:** *Flaky* (intermitente por tiempos/datos compartidos) vs. *Frágil* (se rompe por cambios cosméticos de HTML).

#### Cómo aplicarlo en tus proyectos y trabajo
- **Atributos `data-testid` en tu frontend:** Cuando desarrolles React/Vue/Next/Angular, añade `data-testid="btn-confirmar-pedido"` a los elementos interactivos clave. Así tus tests E2E (con **Selenium**, **Playwright** o **Cypress**) no se rompen si alguien cambia clases CSS o textos.
- **Pirámide de Pruebas (mantén E2E delgado):** Reserva Selenium/Playwright para los **5–10 flujos críticos de negocio** (login, checkout, reserva, creación principal) en modo Headless dentro del CI, y cubre las variantes combinatorias en pruebas unitarias y de API.
- **Aplica POM siempre** y guarda screenshots/traces como artefactos del CI cuando un test E2E falle para depurar en segundos sin "en mi máquina sí funciona".

---

### Módulo 12 · Pruebas de Regresión e Integración Continua (CI)

#### Fundamentos técnicos clave
- **Confirmación vs. Regresión:**
  - *Confirmación:* re-ejecutar el caso que falló para probar que el fix funciona.
  - *Regresión:* re-ejecutar casos que antes pasaban para probar que el fix no rompió nada más.
- **Análisis de impacto:** Distinguir pruebas de **impacto directo** (invocan el método cambiado) e **impacto indirecto** (consumidores aguas arriba).
- **Smoke Test (Prueba de Humo):** Batería mínima y ultrarrápida que verifica que el sistema arranca y sus funciones críticas responden antes de correr suites pesadas.
- **Repetibilidad vs. Reproducibilidad:** Mismo resultado en tu PC (*repetible*) vs. mismo resultado en un runner limpio de CI (*reproducible*).
- **Pipeline CI (GitHub Actions + Maven):** Disparado en `push` y `pull_request` sobre `ubuntu-latest` ejecutando `mvn --batch-mode --no-transfer-progress verify` (fases: `validate` con Checkstyle → `compile` → `test` con JUnit + Cucumber → `verify`). *Ojo:* si falla análisis estático en `validate`, los tests no corren.

#### Cómo aplicarlo en tus proyectos y trabajo
- **CI obligatorio desde el Día 1 en cada repositorio:** Configura `.github/workflows/ci.yml` con Quality Gates encadenados:
  1. **Lint / Análisis estático** (Checkstyle / Ruff / ESLint).
  2. **Unit + Integration Tests** + reporte de cobertura.
  3. **Smoke / E2E Headless** (en PRs a `main` o nightly).
  4. **Publicación de artefactos** (reportes Surefire/JUnit XML, Cucumber HTML, screenshots de fallos).
- **Branch Protection Rules en GitHub:** Bloquea el merge a `main` si el workflow de CI no está en verde y si no hay al menos 1 aprobación de Code Review.
- **Estrategia de suites por velocidad:** En cada commit/PR corre *Lint + Unit + Smoke* (< 3–5 min); deja *Regresión E2E completa + Carga* para merges a `main` o ejecuciones nocturnas (*nightly builds*).

---

### Módulo 13 · Verificación de Atributos No Funcionales (Rendimiento, Seguridad, Usabilidad)

#### Fundamentos técnicos clave
- **Criterios medibles obligatorios:** Declarar siempre operación, carga/muestras, `0 %` errores funcionales, umbral (ej. `p95 ≤ 500 ms`) y ambiente.
- **Funcionalidad bajo carga:** Un `HTTP 200` rápido con respuesta errónea o corrupta **NO pasa**. Siempre validar el contenido con aserciones.
- **Tipos de pruebas de rendimiento:**
  - *Carga (Load):* tráfico esperado normal/pico planificado.
  - *Estrés (Stress):* superar el límite para ver cómo degrada y si se recupera.
  - *Picos (Spike):* salto brusco repentino de usuarios.
  - *Resistencia (Soak):* carga sostenida por horas para hallar memory leaks o agotamiento de conexiones (1 minuto no prueba resistencia).
  - *Escalabilidad:* comparar rendimiento al añadir recursos (1 vs. 2 nodos; no medible en 1 sola laptop).
- **Seguridad (OWASP ZAP):** Diferenciar **Autenticación** (quién eres) vs. **Autorización** (qué puedes hacer), validación de entradas, manejo de sesiones y errores sin exponer stacktraces. ZAP en modo pasivo (observa tráfico) vs. activo (inyecta ataques). **0 alertas ≠ sistema seguro** y toda alerta debe confirmarse para descartar falsos positivos.
- **Usabilidad, Accesibilidad (W3C WAI / teclado) y Compatibilidad:** Declarar explícitamente qué combinaciones se probaron y cuáles no.

#### Cómo aplicarlo en tus proyectos y trabajo
- **Define SLAs/SLOs desde el diseño:** Antes de lanzar una API, acuerda métricas concretas (`p95 < 300 ms` con 50 usuarios concurrentes, tasa de error `< 0.1 %`).
- **Seguridad integrada al pipeline (DevSecOps):**
  - *SAST (estático):* SonarQube, Semgrep o CodeQL en cada PR.
  - *SCA (dependencias):* Dependabot / Trivy / `npm audit` / `pip-audit`.
  - *DAST (dinámico):* **OWASP ZAP Baseline Scan** (modo pasivo) en ambiente de staging dentro de GitHub Actions.
  - *Regla de backend:* jamás devolver stacktraces crudos al cliente (usar códigos HTTP estándar + ID de correlación para logs internos) y validar autorización a nivel de recurso (evitar IDOR: que el usuario A no pueda ver/modificar el pedido del usuario B).
- **Accesibilidad básica en Frontend:** Verifica navegación completa con teclado (`Tab`, `Enter`, `Esc`), contraste y etiquetas `aria-label` con **Lighthouse** o **axe-core**.

---

### Módulo 14 · Gestión de Defectos, Métricas e Informe Final de V&V

#### Fundamentos técnicos clave
- **Discrepancia vs. Defecto Confirmado:** Duplicados, falta de info y caídas de ambiente (**bloqueos**) **no** se cuentan como defectos del producto.
- **Ciclo de vida:** `Nuevo → Clasificado → Asignado → Corregido → Verificado → Cerrado` (si vuelve a fallar → **Reabierto** con el **mismo ID**). *Corregido ≠ Cerrado.*
- **Severidad vs. Prioridad:**
  - *Severidad:* impacto técnico/operativo del fallo.
  - *Prioridad:* urgencia de negocio para resolverlo.
- **Las 10 Métricas clave (siempre con versión, alcance, numerador, denominador y fecha de corte):**
  1. *Cobertura de requisitos por ejecución:* $\text{Req. ejecutados} / \text{Req. aprobados}$.
  2. *Cobertura de requisitos conforme:* $\text{Req. con evidencia conforme} / \text{Req. aprobados}$.
  3. *Balance de casos:* $\text{Completados} = \text{Aprobados} + \text{Fallidos}$; $\text{Planificados} = \text{Completados} + \text{Bloqueados} + \text{Pendientes}$.
  4. *Avance de ejecución:* $\text{Completados} / \text{Planificados}$.
  5. *Tasa de aprobación:* $\text{Aprobados} / \text{Completados}$ (sin bloqueados).
  6. *Cobertura de código:* líneas/ramas (JaCoCo); si no corrió → *"sin dato"*.
  7. *Densidad de defectos:* $\text{Defectos confirmados} / \text{KLOC}$ (si no hay tamaño → *"no disponible"*).
  8. *Tasa de detección:* $\text{Defectos hallados} / \text{Período}$.
  9. *Tasa de reapertura:* $\text{Cerrados reabiertos} / \text{Cerrados del conjunto}$.
  10. *Tasa de escape:* $\text{Defectos en producción (plazo fijado)} / \text{Total defectos conocidos}$. Antes de salir a producción → **"no calculable todavía"**.
- **Informe Final de V&V (ISO/IEC/IEEE 29119-3):** Conclusión al inicio, versión/alcance, resumen de ejecución, defectos y métricas con denominadores, desviaciones, **límites de evidencia**, **riesgos residuales** y recomendación (mismas cifras adaptadas a equipo técnico, gestión y negocio).

#### Cómo aplicarlo en tus proyectos y trabajo
- **Plantilla profesional de Bug Report (Jira/GitHub Issues):** Incluye siempre: Versión/Commit, Ambiente, Pasos exactos de reproducción, Resultado esperado vs. observado, Evidencia (log/screenshot/HAR), Severidad y Prioridad. Ahorra horas de ida y vuelta entre QA y Dev.
- **Reportes ejecutivos de Release (Go/No-Go):** Antes de cada despliegue mayor a producción, publica un resumen de 1 página con la conclusión arriba (*Liberar / Liberar con condiciones / Aplazar*), las métricas reales con sus denominadores, qué quedó **bloqueado o no probado** (límites de evidencia) y qué **riesgos residuales** asume negocio al aprobar el pase.
- **Mide Tasa de Reapertura y Tasa de Escape en tu equipo:** Si la reapertura sube, los fixes se están haciendo sin pruebas de confirmación; si los escapes suben, falta fortalecer requisitos o regresión automatizada.

---

## Sección Especial · Guía Profesional de Apache JMeter (Manual Oficial)

> **Referencia oficial:** [Apache JMeter User Manual](https://jmeter.apache.org/usermanual/index.html)
> **Guía completa capítulo por capítulo (Caps. 1 al 25):** [GUIA_COMPLETA_JMETER.md](./GUIA_COMPLETA_JMETER.md) *(incluye CLI flags, Scoping Rules, JDBC/JMS/LDAP/REST/SOAP, Planes Programáticos en Kotlin/Java DSL, Pruebas Distribuidas con RMI SSL, Dashboard APDEX, Tiempo Real con InfluxDB+Grafana, Best Practices con JSR223+Groovy, Component/Properties Reference, Functions, Regex y cURL).*

### 1. Arquitectura y Orden Exacto de Ejecución
Un plan de pruebas (`.jmx`) en JMeter se compone de elementos jerárquicos que se ejecutan en este **orden estricto** dentro de su alcance (*scope*):

```text
1. Configuration Elements  (HTTP Request Defaults, Header Manager, CSV Data Set Config)
2. Pre-Processors          (preparar variables/firmas antes de la petición)
3. Timers                  (pausas / think time ANTES de cada sampler)
4. ▶ SAMPLERS              (HTTP Request, JDBC Request, GraphQL, etc.)
5. Post-Processors         (JSON Extractor / Regex Extractor para tokens e IDs)
6. ▶ ASSERTIONS            (Response Assertion, JSON Assertion, Duration Assertion)
7. ▶ LISTENERS             (recolección de resultados en .jtl / .csv)
```

### 2. Fórmulas Clave del Thread Group y Glosario Oficial
- **Intervalo de arranque entre usuarios virtuales:**
  $$\text{Intervalo (s)} = \frac{\text{Ramp-Up Period (s)}}{\text{Number of Threads (users)}}$$
  *(Si `Ramp-Up = 0`, todos los hilos arrancan simultáneamente).*
- **Total de solicitudes planificadas:**
  $$\text{Total Muestras} = \text{Number of Threads} \times \text{Loop Count}$$
- **Relación obligatoria de tiempos (`glossary.html`):**
  $$\text{Connect Time} \le \text{Latency} \le \text{Elapsed Time}$$
  - *Connect Time:* handshake TCP + SSL/TLS.
  - *Latency:* hasta recibir el **primer byte** (TTFB).
  - *Elapsed Time:* hasta recibir el **último byte** (tiempo de respuesta completo).
- **Throughput:** $\text{Solicitudes completadas} / \text{Tiempo total}$ (`req/s`).
- **Error %:** Incluye errores de red/HTTP **y fallos de Assertions**.
- **Percentiles (`90%`, `95%`, `99% Line`):** Siempre preferir `p95` / `p99` sobre el promedio en reportes laborales porque el promedio oculta colas lentas.

### 3. Best Practices Obligatorias en el Ámbito Laboral (`best-practices.html`)
1. **Regla #1 — NUNCA corras pruebas de carga en la GUI:** Usa la GUI solo para diseñar y depurar el `.jmx`. En ejecución real (local dedicada o CI/CD) usa siempre **modo CLI (Non-GUI)** con generación automática de dashboard HTML:
   ```bash
   jmeter -n -t plan_carga.jmx -l resultados.jtl -e -o reporte_html/
   ```
2. **Deshabilita Listeners pesados durante la carga:** `View Results Tree` y `View Results in Table` devoran RAM/CPU y sesgan tus métricas. Usa formato **CSV** (no XML) con `-l`.
3. **Asserts obligatorios en cada Sampler:** Agrega siempre `Response Assertion` (código HTTP + contenido esperado o `JSON Assertion`). Sin aserciones, una API que devuelve `HTTP 200 {"error": "sin stock"}` aparece como `0 % Error`.
4. **Parametriza con `CSV Data Set Config` y correlaciona con `JSON Extractor`:** Evita golpear siempre el mismo ID (que puede quedar en caché o agotar stock en la 1.ª iteración). Extrae JWTs/tokens de login dinámicamente con `JSON Extractor`.
5. **Usa `Timers` (ej. `Uniform Random Timer`):** Simula pausas reales de usuarios (*think time*) para no generar un ataque DDoS artificial que no refleja el uso real.
6. **Separa generador de carga y servidor bajo prueba:** Si JMeter y tu backend corren en la misma máquina, compiten por CPU/RAM y los números no sirven para dimensionar producción.
7. **JMeter ≠ Navegador:** JMeter trabaja a nivel de protocolo HTTP/API (no ejecuta JS ni renderiza CSS/DOM). Para medir tiempos de renderizado frontend (LCP, INP, CLS), usa **Lighthouse / Playwright**; para estrés de APIs y backend, usa **JMeter** (o alternativas modernas como **k6** / **Locust** aplicando exactamente los mismos principios).

---

## Blueprint Accionable: Cómo Implementar V&V desde Hoy en tus Proyectos

### Nivel 1 · Proyecto Personal o MVP (Setup en 1 hora)
- [ ] Escribe requisitos/historias verificables con criterios `Given/When/Then` (M03, M09).
- [ ] Configura un linter/análisis estático + tests unitarios parametrizados con límites (M04, M05, M07).
- [ ] Agrega 1 workflow básico en `.github/workflows/ci.yml` que corra en cada `push`/`PR` (M12).

### Nivel 2 · Proyecto de Equipo / Startup (Estándar Profesional)
- [ ] Plantilla de PR con checklist de revisión técnica + Branch Protection en `main` (M04, M12).
- [ ] Pirámide equilibrada: Unitarias (AAA, Fakes) + Integración (BD real/Testcontainers) + 3–5 E2E críticos con Page Object Model y `data-testid` en modo Headless (M07, M08, M11).
- [ ] Reporte de cobertura (JaCoCo/`pytest-cov`) y trazabilidad Ticket ↔ Commit ↔ Test (M03, M08).
- [ ] Plantilla estandarizada de Bug Reports (Severidad vs. Prioridad, pasos reproducibles) (M14).

### Nivel 3 · Producto en Producción / Entorno Corporativo (Nivel Senior)
- [ ] Plan de V&V basado en riesgos (`P × I`), criterios de Entrada/Salida y aceptación explícita de riesgos residuales (M02, M14).
- [ ] Escenarios BDD ejecutables para reglas core del negocio (M09, M10).
- [ ] Pruebas de rendimiento automatizadas con **JMeter CLI** (o k6) en staging con umbrales `p95` + escaneo de seguridad **OWASP ZAP** y SAST/SCA en CI (M13 + JMeter).
- [ ] Informe de Release (Go/No-Go) con métricas honestas (denominadores explícitos, límites de evidencia) y post-mortems enfocados en eliminar **escapes** (M01, M14).

---

## Bibliografía y Documentación Oficial de Referencia

Referencias fundamentales de ingeniería de pruebas, estándares internacionales y documentación oficial:

- **Libros fundamentales:**
  - Maurício Aniche — *Effective Software Testing: A Developer's Guide* (Manning, 2022) *(el más práctico para desarrolladores)*.
  - Paul Ammann & Jeff Offutt — *Introduction to Software Testing* (2nd ed., 2016).
  - Gerard Meszaros — *xUnit Test Patterns: Refactoring Test Code* (2007) *(referencia clásica de dobles de prueba y arquitectura de tests)*.
  - Kent Beck — *Test-Driven Development: By Example* (2002).
  - Lisa Crispin & Janet Gregory — *Agile Testing* (2009).
  - Glenford J. Myers — *The Art of Software Testing* (2004).
- **Estándares y Guías:**
  - **ISO/IEC/IEEE 29119** (Software Testing) · **ISO/IEC/IEEE 29148** (Requisitos) · **IEEE 1028 / ISO 20246** (Revisiones).
  - **ISTQB** Certified Tester Foundation Level (CTFL v4.0) · **IEEE SWEBOK Guide**.
  - **OWASP** Web Security Testing Guide (WSTG).
- **Documentación técnica oficial:**
  - Apache JMeter User Manual: https://jmeter.apache.org/usermanual/index.html
  - JUnit 5 User Guide · Mockito · JaCoCo · Cucumber & Gherkin · Selenium WebDriver · OWASP ZAP · Jenkins / GitHub Actions.
