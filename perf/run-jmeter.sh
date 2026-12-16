#!/usr/bin/env bash
set -euo pipefail

# Uso: ./perf/run-jmeter.sh <plan.jmx> [host] [threads] [loops] [rampup] [port]
TEST_PLAN="${1:?Debes indicar la ruta al archivo .jmx}"
HOST="${2:-localhost}"
THREADS="${3:-10}"
LOOPS="${4:-20}"
RAMPUP="${5:-10}"
PORT="${6:-8080}"

if ! command -v jmeter >/dev/null 2>&1; then
  echo "Error: 'jmeter' no esta en el PATH. Agrega \$JMETER_HOME/bin al PATH." >&2
  exit 1
fi

if [ ! -f "$TEST_PLAN" ]; then
  echo "Error: No existe el Test Plan: $TEST_PLAN" >&2
  exit 1
fi

TIMESTAMP="$(date +%Y%m%d_%H%M%S)"
RUN_DIR="perf/results/run_${TIMESTAMP}"
JTL_FILE="${RUN_DIR}/resultados.jtl"
LOG_FILE="${RUN_DIR}/jmeter.log"
HTML_DIR="${RUN_DIR}/report_html"

mkdir -p "$RUN_DIR"

echo "Iniciando prueba JMeter CLI (Non-GUI)..."
echo "  Plan: ${TEST_PLAN} | Host: ${HOST}:${PORT} | Hilos: ${THREADS} | Ramp-Up: ${RAMPUP}s | Loops: ${LOOPS}"

jmeter -n \
  -t "$TEST_PLAN" \
  -l "$JTL_FILE" \
  -j "$LOG_FILE" \
  -e -o "$HTML_DIR" \
  -f \
  -Jhost="$HOST" \
  -Jport="$PORT" \
  -Jthreads="$THREADS" \
  -Jrampup="$RAMPUP" \
  -Jloops="$LOOPS"

echo "Prueba completada. Dashboard HTML generado en: ${HTML_DIR}/index.html"
