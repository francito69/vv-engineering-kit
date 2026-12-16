# Guía Profesional Completa del Manual Oficial de Apache JMeter (Capítulos 1 al 25)

> **Fuente revisada capítulo por capítulo:** [Apache JMeter User Manual](https://jmeter.apache.org/usermanual/index.html) (25 capítulos / 27 secciones oficiales).
> **Enfoque:** Todo el conocimiento técnico valioso del manual oficial, condensado con comandos exactos, propiedades reales, trampas comunes y su aplicación directa en proyectos de ingeniería y entornos laborales.

---

## Bloque 1 · Arranque, Arquitectura y Reglas del Motor (Capítulos 1–3)

### Cap. 1 · Getting Started (`get-started.html`)
- **Regla de flujo en producción:** GUI **solo** para diseñar y depurar (`Templates → Recording`, `Validate` en Thread Group, `View Results Tree` con testers). **Toda prueba de carga se ejecuta en modo CLI (`-n`).**
- **Instalación y JVM:**
  - Instalar en ruta **sin espacios** (evita errores en modo remoto) y usar **JDK 8+** (necesario por `keytool` para certificados HTTPS del Recorder).
  - Personalizar memoria permanentemente en `bin/setenv.sh` o `bin/setenv.bat` (`HEAP="-Xms2g -Xmx4g -XX:MaxMetaspaceSize=512m"`, `GC_ALGO` usa G1GC por defecto).
- **Classpath (regla crítica):** Como JMeter arranca con `java -jar`, la variable `CLASSPATH` y `-cp` se **ignoran silenciosamente**.
  - `JMETER_HOME/lib/` → drivers JDBC, clientes JMS y librerías de soporte (`.jar`, nunca `.zip`).
  - `JMETER_HOME/lib/ext/` → **solo** plugins/componentes de JMeter.
  - Alternativa en `user.properties`: `plugin_dependency_paths` (preferido sobre `user.classpath`) y `search_paths`.
- **Orden estricto de carga de propiedades:** `jmeter.properties` (o `-p`) → `-j logfile` → **`user.properties`** (donde SIEMPRE debes poner tus cambios) → `system.properties` → flags CLI (`-q`, `-J`, `-S`, `-D`, `-G`, `-L`).
- **Flags CLI esenciales para tu trabajo y CI/CD:**
  ```bash
  jmeter -n -t plan.jmx -l resultados.jtl -j ejecucion.log -e -o reporte_html/ -f \
         -Jhost=staging.miapp.com -Jthreads=50 -Jloops=20
  ```
  - `-n`: Non-GUI (CLI). `-t`: plan `.jmx`. `-l`: archivo de resultados `.jtl`. `-j`: log (soporta timestamps `'jmeter_'yyyyMMdd'.log'`).
  - `-e -o <dir>`: genera Dashboard HTML al finalizar (`-f` borra resultados/carpeta previos). `-g <csv> -o <dir>`: genera dashboard desde un `.jtl` ya existente.
  - `-Jprop=val`: propiedad local. `-Gprop=val` (o `-Gfile.properties`): propiedad **global** enviada a todos los workers remotos. `-Dprop=val`: propiedad JVM. `-q extra.properties`: archivo adicional. `-Lcat=DEBUG`: nivel Log4j2.
  - Proxy saliente: `-H host -P port -N "*.local|localhost" -u user -a pass`.
  - Remoto: `-r` (usa `remote_hosts`), `-R s1,s2` (lista manual), `-X` (apaga workers al terminar).

### Cap. 2 · Building a Test Plan (`build-test-plan.html`)
- **Reutilización rápida:** `Save Selection As…` y `Merge` permiten compartir módulos `.jmx` entre compañeros.
- **Detener pruebas en CLI (`Stop` vs `Shutdown`):** JMeter escucha comandos UDP en el puerto `4445` (hasta `4455`, solo desde el mismo host):
  - `bin/shutdown.sh` / `.cmd` → parada **elegante** (deja terminar los samplers en ejecución).
  - `bin/stoptest.sh` / `.cmd` → parada **abrupta** (interrumpe samplers activos).
- **Errores:** Fallos internos/sintaxis van a `jmeter.log`; errores HTTP (404/500) van al `SampleResult` en el `.jtl`, no a `jmeter.log`. *(Ojo: una variable mal escrita no lanza error, se envía literalmente como `${miVar}`).*

### Cap. 3 · Elements of a Test Plan (`test_plan.html`)
- **Functional Test Mode (Test Plan):** Mantener **DESACTIVADO** en pruebas de carga (guarda todas las respuestas completas y destruye el rendimiento).
- **Orden estricto de ejecución por Sampler:**
  `1. Config Elements` → `2. Pre-Processors` → `3. Timers` → **`4. Sampler`** → `5. Post-Processors` → **`6. Assertions`** → **`7. Listeners`** *(5–7 solo si `SampleResult != null`)*.
- **Reglas de Alcance (Scoping Rules) y trampas:**
  - Samplers y Logic Controllers son **ordenados**; Config, Timers, Pre/Post, Assertions y Listeners son **jerárquicos** (aplican a todos los samplers hermanos y descendientes).
  - Si hay varios **Timers** en el mismo alcance, **sus tiempos se suman**. Para una pausa en un solo punto exacto, usa `Flow Control Action`.
  - `User Defined Variables (UDV)` se evalúa **una sola vez al inicio** sin importar su ubicación.
  - Managers (`Cookie`, `Header`, `Auth`) tienen reglas especiales (los `* Defaults` se fusionan; evita duplicar Cookie/Auth Managers en el mismo alcance).
- **Properties vs. Variables (patrón CI/CD):**
  - **Variables (`${var}`):** locales a cada hilo.
  - **Properties (`${__P(prop,default)}`):** globales a toda la JVM.
  - *Aplicación laboral:* Parametriza siempre `host`, `port`, `threads`, `rampup`, `duration` con `${__P(threads,10)}` para poder lanzar pruebas de humo, carga o estrés con el **mismo `.jmx`** desde GitHub Actions/Jenkins pasando `-Jthreads=...`.

---

## Bloque 2 · Pruebas por Protocolo y Planes Programáticos (Capítulos 4–11b)

### Caps. 4 y 5 · Web y Web Avanzado (`build-web-test-plan.html`, `build-adv-web-test-plan.html`)
- **Esqueleto estándar web:** `Thread Group` → `HTTP Request Defaults` (host/puerto/protocolo) → `HTTP Cookie Manager` (sesiones por hilo) → `HTTP Header Manager` (`Content-Type`, `Authorization`, `User-Agent`) → `HTTP Request` samplers.
- **Same user on each iteration (Thread Group):** Controla si cada iteración mantiene cookies/caché/conexión SSL (mismo usuario) o las limpia (usuario nuevo).
- **Sesiones sin cookies:** `HTTP URL Re-writing Modifier` (soporta `Cache Session Id` y `;jsessionid=` con Path Extension).

### Cap. 6 · Base de Datos / JDBC (`build-db-test-plan.html`)
- Copiar el `.jar` del driver (Postgres, MySQL, Oracle, SQL Server) a `JMETER_HOME/lib/`.
- Configurar `JDBC Connection Configuration` con un `Variable Name` de pool (ej. `appDB`) y referenciarlo desde múltiples `JDBC Request` con consultas parametrizadas (`Parameter values` + `Parameter types`).
- *Uso laboral:* Stress testing de queries/stored procedures, o seed/verificación directa de estado en BD durante pruebas de carga de APIs.

### Caps. 7, 8a y 8b · FTP y LDAP / Extended LDAP (`build-ftp-*`, `build-ldap*`)
- **FTP:** `FTP Request Defaults` + `FTP Request` (carga/descarga de archivos).
- **LDAP / Extended LDAP:** Útil en entornos corporativos con Active Directory / OpenLDAP. `LDAP Extended Request` exige ciclo explícito (`Thread bind` → `Search/Compare/Add/Modify/Rename/Delete` → `Thread unbind`), soporta LDAPS (`636`), `Modify` atómico y reglas estrictas de escape en DNs (`\+`, `\\`). *Ojo:* `Time limit` en Search es límite del servidor, no timeout de red del cliente.

### Cap. 9 · WebServices REST y SOAP (`build-ws-test-plan.html`)
- Ambos usan el **`HTTP Request`** estándar (no existe un sampler SOAP separado):
  - **REST:** Método (`GET/POST/PUT/PATCH/DELETE`), payload JSON en **`Body Data`**, y `Content-Type: application/json` + `Authorization: Bearer ...` en `HTTP Header Manager`.
  - **SOAP:** Sobre XML en `Body Data` (namespaces `xmlns` exactos del WSDL) y header `SOAPAction` si el servicio (.NET) lo exige.

### Caps. 10 y 11a · Mensajería JMS (`build-jms-point-to-point-*`, `build-jms-topic-*`)
- Copiar JARs del broker (ej. `activemq-all.jar`) a `JMETER_HOME/lib/`.
- **Point-to-Point (Queues):** `Communication Style = Request Response` usando `Request Queue` y `Reply Queue`.
- **Pub/Sub (Topics):** 2 Thread Groups (`JMS Subscriber` + `JMS Publisher`). Usar `Setup on Each sample` si el nombre del destino usa variables `${...}`, y configurar **`Number of samples to aggregate`** (ej. 10) para evitar saturar JMeter con mensajes muy pequeños.

### Cap. 11b · Test Plans Programáticos (`build-programmatic-test-plan.html`)
- **Tests-as-Code (JMeter 5.6+):** En vez de mantener XML `.jmx` gigantes difíciles de revisar en Pull Requests, puedes construir planes en **Kotlin DSL** (`testTree { ... }`) o **Java DSL** (`TreeBuilders.testTree(...)`) usando **`ListedHashTree`** (*nunca* `HashTree`, porque pierde el orden de los elementos).
- **Truco productivo:** En la GUI de JMeter, haz clic derecho sobre cualquier rama → **`Copy Code`** para generar automáticamente el código Kotlin DSL equivalente.

---

## Bloque 3 · Resultados, Distribución, Dashboard y Tiempo Real (Capítulos 12–15)

### Cap. 12 · Listeners y Gestión de `.jtl` (`listeners.html`)
- **CSV vs. XML:** En pruebas de carga usar siempre **CSV** (defecto, mínimo overhead). XML solo si necesitas guardar `responseData`/headers completos (o mejor: Post-Processor **Save Responses to a file** que guarda aparte y no infla el `.jtl`).
- **Memoria:** Casi todos los listeners retienen copias de muestras en RAM. Los únicos ligeros son `Simple Data Writer`, `Summary Report`, `JSR223 Listener` y `Mailer Visualizer`. En CLI, deshabilita todos los listeners del `.jmx` y usa `-l resultados.jtl`.
- **Variables custom en el CSV:** Agrega `sample_variables=USER_ID,ORDER_ID` en `user.properties` para exportar variables JMeter como columnas extra en tu `.jtl`.
- **Fusión de resultados:** Al cargar varios `.jtl` en GUI (*Browse…*), JMeter **acumula** los datos sin borrar los anteriores (útil para consolidar corridas).

### Cap. 13 · Pruebas Distribuidas / Remote Testing (`remote-test.html`)
- **Arquitectura:** 1 Controller CLI + N Workers (`jmeter-server`, puerto RMI `1099`, mismos JARs, misma versión exacta de Java y JMeter).
- **Seguridad SSL (obligatoria desde JMeter 4.0):** Ejecutar `bin/create-rmi-keystore.sh` (genera `rmi_keystore.jks` válido 7 días) y copiarlo al controller y a todos los workers. En redes con firewall, fijar `server.rmi.localport` y `client.rmi.localport`.
- **Modo de envío:** `StrippedBatch` (defecto) quita `responseData` de muestras exitosas y envía en lotes (`100` muestras o `60 s`) para no saturar red/controller.
- **3 trampas operativas que todo ingeniero debe saber:**
  1. **JMeter NO divide los hilos:** 500 hilos × 4 workers = **2 000 hilos reales**.
  2. **Los CSV NO se transfieren automáticamente:** debes copiar (y particionar si los usuarios son únicos) los archivos CSV en cada worker.
  3. **Tolerancia a fallos en nube:** `client.tries`, `client.retries_delay` y `client.continue_on_fail=true`.

### Cap. 14 · Dashboard Report HTML y APDEX (`generating-dashboard.html`)
- **Generación:** Al terminar (`jmeter -n -t plan.jmx -l res.jtl -e -o dash/`) o a posteriori desde CSV (`jmeter -g res.jtl -o dash/`).
- **Configuración clave en `user.properties`:**
  - **APDEX global y por transacción:** `jmeter.reportgenerator.apdex_satisfied_threshold=500`, `apdex_tolerated_threshold=1500`, y `apdex_per_transaction=login:500|1500;checkout:1000|2500`.
  - **Granularidad:** `overall_granularity=60000` (ms; bajar a `5000` en pruebas cortas, **nunca ≤ 1000 ms**).
  - **Percentiles consistentes con GUI:** `aggregate_rpt_pct1=90`, `pct2=95`, `pct3=99` y `backend_metrics_percentile_estimator=R_3`.
  - **Gráficos custom:** `CustomGraphConsumer` permite graficar cualquier `sample_variable` del CSV.
- **Entregables gerenciales:** Incluye tablas de **APDEX**, **Statistics**, **Errors**, **Top 5 Errors by Sampler** y **15 gráficos interactivos** (*Response Times Over Time*, *Percentiles Over Time*, *Active Threads*, *TPS*, *Hits/s*, *Response Codes/s*, *Latencies*, *Connect Time*, etc.). *(Nota: en modo distribuido, "Times vs Threads" solo muestra hilos de 1 nodo).*

### Cap. 15 · Resultados en Tiempo Real (`realtime-results.html`)
- **`Backend Listener` + InfluxDB / Graphite + Grafana:** Envía métricas asíncronas en vivo (`ok/ko/all`, `min/max/avg/pct90/95/99`, `active threads`, `hits/s`, `bytes`) para monitorear pruebas largas (Soak/Stress) en tiempo real y **correlacionar tiempos de respuesta con CPU/RAM/DB del servidor** en un mismo dashboard de Grafana.
- **InfluxDB v2:** Configurar `influxdbToken` y pasar `org` y `bucket` en `influxdbUrl`. En Graphite preferir `PickleGraphiteMetricsSender` para alto volumen.

---

## Bloque 4 · Buenas Prácticas y Metodología Profesional (Capítulos 16–17)

### Cap. 16 · Best Practices Oficiales (`best-practices.html`)
1. **Evita *Coordinated Omission*:** No sobrecargues el generador de carga (si JMeter se queda sin CPU/RAM, las mediciones son falsas). Calibra el límite de tu máquina con `JavaTest Sampler` y usa `Delay Thread creation until needed`.
2. **Ahorra RAM/CPU:** CLI mode (`-n`), **cero Listeners en el `.jmx`** (usar `-l`), formato **CSV**, `Functional Test Mode` OFF, minimizar assertions, y **pre-generar datos aleatorios en CSV** antes de correr.
3. **Scripting de alto rendimiento (JSR223 + Groovy):**
   - **Nunca uses BeanShell ni JavaScript** (lentos, no compilables). Usa siempre **JSR223 + Groovy** con **"Cache compiled script if available"** marcado.
   - **Trampa mortal del cacheo:** **JAMÁS** escribas `${miVar}` dentro de un script Groovy cacheado (solo evaluará el primer valor compilado). Usa siempre `vars.get("miVar")` / `vars.put(...)` o el campo `Parameters`.
4. **Grabación limpia:** En `HTTP(S) Test Script Recorder`, excluye estáticos con *Exclude Patterns*, agrupa bajo `Recording Controller` y define `User Defined Variables` (ej. `host`) antes de grabar para sustitución automática.
5. **Nunca edites `jmeter.properties`:** Sobrescribe siempre en **`user.properties`** para facilitar actualizaciones de JMeter.

### Cap. 17 · "Help! My boss wants me to load test our web app!" (`boss.html`)
Metodología exacta para afrontar un encargo real en tu empresa:
1. **5 preguntas obligatorias antes de tocar JMeter:** (1) Carga promedio esperada, (2) Carga pico esperada, (3) Ventana segura fuera de horario (asumiendo riesgo de caída), (4) Cómo maneja estado la app (cookies, tokens, URL rewriting), (5) Objetivo técnico/negocio concreto.
2. **Involucra a Red y Arquitectura desde el inicio:** Necesitas apoyo para topología/firewalls/aprovisionamiento y para analizar cuellos de botella *white-box* cuando aparezcan fallos reales.
3. **Secuencia progresiva en 4 fases:** `1. Smoke/Test bajo volumen` → `2. Benchmark (carga promedio)` → `3. Load-test (carga pico)` → `4. Destructive/Stress test (punto de quiebre)`.
4. **Tuning del generador:** Documentar hardware/SO exacto; en Linux subir límites de sockets con `ulimit -n unlimited`; usar `ping`, `nslookup`/`dig` y `traceroute` para aislar problemas de red/DNS; ejecutar siempre en CLI (evita que el hilo AWT de Java distorsione la inyección).

---

## Bloque 5 · Referencia Técnica Rápida del Manual (Capítulos 18–25)

### Cap. 18 · Component Reference (`component_reference.html`) — Los que sí usarás en producción
| Categoría | Componentes imprescindibles y tips clave |
| :--- | :--- |
| **Thread Groups** | `Thread Group` (clásico), `setUp` / `tearDown Thread Group` (seed/limpieza), `Open Model Thread Group` (DSL por tasa de llegada `rate(10/sec) random_arrivals(1 min)`). |
| **Samplers** | `HTTP Request` (siempre **HttpClient4**, `Follow Redirects` sobre `Redirect Automatically`, variante `GraphQL HTTP Request`), `JSR223 Sampler` (Groovy), `JDBC Request`, `Debug Sampler`. |
| **Logic Controllers** | `If Controller` (marcar *Interpret Condition as Variable Expression* + `${__groovy(...)}` o `${JMeterThread.last_sample_ok}`), `While`, `ForEach` (recorre `var_1..N`), `Transaction Controller` (agrupa flujo E2E; `Generate Parent Sample` según necesidad), `Once Only` (login), `Critical Section` (mutex en 1 JVM), `Module` / `Include` (`Test Fragment`). *(Nota: `Throughput Controller` controla % de ejecuciones, NO req/s).* |
| **Config Elements** | `CSV Data Set Config` (sharing modes, recycle/stop on EOF), `HTTP Request Defaults`, `HTTP Header Manager`, `HTTP Cookie Manager`, `HTTP Cache Manager`, `HTTP Authorization Manager`, `DNS Cache Manager` (vital con AWS ELB/CDN), `Keystore Configuration` (mTLS). |
| **Timers** | `Uniform` / `Gaussian` / `Poisson Random Timer` (think time realista), `Constant Throughput Timer` (req/min), **`Precise Throughput Timer`** (llegadas Poisson exactas con semilla repetible), `Synchronizing Timer` (picos simultáneos; poner siempre `Timeout > 0`). |
| **Post-Processors** | **`JSON Extractor`** (JSONPath, múltiples vars separadas por `;`), `JSON JMESPath Extractor`, **`Boundary Extractor`** (el más rápido para texto/HTML entre fronteras fijas), `Regular Expression Extractor`, `CSS Selector Extractor`, `JSR223 PostProcessor`. |
| **Assertions** | `Response Assertion` (`Ignore status` si esperas 4xx/5xx), `JSON Assertion`, `Duration Assertion` (SLA máximo por request), `JSR223 Assertion`. |
| **Listeners** | `View Results Tree` (solo debug; testers integrados de JSON/Regex/Boundary), `Backend Listener` (InfluxDB/Graphite), `Summariser` (resumen CLI cada 30 s). |

### Cap. 19 · Properties Reference (`properties_reference.html`) — Top ajustes en `user.properties`
- **HTTP/SSL:** `httpclient.reset_state_on_thread_group_iteration=true`, `httpclient4.retrycount=0`, `httpclient4.time_to_live=60000`, `CookieManager.save.cookies=true` (expone `${COOKIE_*}`), `sampleresult.default.encoding=UTF-8`.
- **Resultados:** `jmeter.save.saveservice.output_format=csv`, `connect_time=true`, `latency=true`, `sample_variables=VAR1,VAR2`.
- **Dashboard & Percentiles:** `jmeter.reportgenerator.apdex_satisfied_threshold`, `overall_granularity`, `aggregate_rpt_pct1/2/3`, `backend_metrics_percentile_estimator=R_3`.
- **Motor & Regex:** `timer.factor=1.0f` (escala global de think times), `jmeter.regex.engine=jdk` (motor Java nativo desde 5.5), `jsr223.compiled_scripts_cache_size=100`, `mode=StrippedBatch`.

### Cap. 20 · Functions (`functions.html`) — Catálogo de productividad
Sintaxis `${__funcion(arg1,arg2)}` (escapar comas literales con `\,`; usar `/` en rutas Windows):
- **Propiedades/Vars:** `${__P(prop,default)}`, `${__setProperty(prop,val)}` (pasar datos entre Thread Groups), `${__V(Var${N})}` (variables anidadas), `${__evalVar(v)}`, `${__split(str,var,delim)}`.
- **Scripting rápido:** `${__groovy(vars.get("x").toInteger() + 1)}`, `${__jexl3(cond)}`.
- **Datos sintéticos:** `${__UUID}`, `${__Random(1,100)}`, `${__RandomString(10,abc123)}`, `${__RandomDate(yyyy-MM-dd,2026-01-01,2026-12-31)}`, `${__counter(TRUE)}` (por hilo) / `FALSE` (global).
- **Tiempo:** `${__time(yyyy-MM-dd'T'HH:mm:ss)}`, `${__timeShift(yyyy-MM-dd,,P7D,,)}` (sumar/restar duraciones ISO-8601), `${__dateTimeConvert(...)}`.
- **Encoding/Hash/Debug:** `${__urlencode(s)}`, `${__digest(SHA-256,texto)}`, `${__threadNum}`, `${__machineIP}`, `${__log(msg,INFO)}`.
- **Variables predefinidas:** `${JMeterThread.last_sample_ok}`, `${START.YMD}`, `${TESTSTART.MS}`, `${COOKIE_nombre}`.

### Cap. 21 · Regular Expressions (`regular_expressions.html`)
- Sintaxis Perl5 (Jakarta ORO por defecto; cambiable a JDK en 5.5+) **sin delimitadores `/ /`**. Modificadores inline: `(?i)`, `(?s)`, `(?m)`.
- En `Regular Expression Extractor`: grupos `()` referenciados en Template como `$1$`, `$2$`, `$0$`; `Match No.`: `1` (primero), `0` (aleatorio), `-1` (todos en `var_1..N` + `var_matchNr`).
- Preferir clases negadas `value="([^"]+)"` sobre `(.+?)` por velocidad.
- **Regla de oro de extracción:** JSON → **`JSON Extractor`**; texto con prefijo/sufijo fijo → **`Boundary Extractor`** (más rápido); patrón complejo no estructurado → **`Regular Expression Extractor`**.

### Cap. 22 · Hints and Tips (`hints_and_tips.html`)
- **Compartir datos entre Thread Groups:** Usar Properties (`__setProperty`/`__P`) para valores puntuales (ej. token OAuth generado en `setUp Thread Group`) o archivos CSV para grandes volúmenes.
- **Atajos de teclado (GUI):** `Ctrl+0` Thread Group, `Ctrl+1` HTTP Request, `Ctrl+2` Regex Extractor, `Ctrl+3` Response Assertion, `Ctrl+4` Constant Timer, `Ctrl+6` JSR223 Post, `Ctrl+8` Debug Sampler, `Ctrl+9` View Results Tree.
- **Backups automáticos:** JMeter guarda hasta 10 backups del `.jmx` en `${JMETER_HOME}/backups`.
- **HiDPI (Java 9+):** `JVM_ARGS="-Dsun.java2d.uiScale=200%"`.

### Cap. 23 · Glossary (`glossary.html`) — Definiciones exactas para reportes
- **Connect Time:** Tiempo de conexión TCP + **handshake SSL** (no se resta de Latency; solo HTTP, TCP y JDBC).
- **Latency:** Hasta recibir la **primera parte** de la respuesta (TTFB).
- **Elapsed Time:** Hasta recibir la **última parte** de la respuesta (sin renderizado ni JS).
- **Median:** Percentil 50. **90% Line:** Percentil 90. **Standard Deviation:** Desviación poblacional (`STDEVP`).
- **Throughput:** `Total Requests / Total Time` (desde inicio del 1.er sample hasta fin del último, incluyendo pausas).
- **Thread Name:** `groupName groupIndex-threadIndex` (1-based).

### Cap. 24 · Importación desde cURL (`curl.html`)
- **Productividad instantánea:** En Chrome DevTools (*Network → Copy as cURL*) o Postman, copia uno o **múltiples comandos `curl`** y pégalos en **`Tools → Import from cURL`**. JMeter genera automáticamente el Test Plan con `HTTP Request`, `Header Manager`, `Cookie Manager`, auth (`-u`), formularios (`-d`/`-F`), proxy y opciones SSL/TLS. Cualquier opción no soportada queda anotada en el campo `Comments` del sampler.

### Cap. 25 · History & Future (`history_future.html`)
- Creado por Stefano Mazzocchi (Apache Software Foundation) originalmente para probar Apache JServ; Top-Level Project desde 2011. Hoja de ruta enfocada en arquitectura pluggable, HTTP/2, modelo asíncrono/pool de hilos y mejoras en REST/SOAP/JMS.
