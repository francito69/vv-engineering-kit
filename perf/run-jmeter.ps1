<#
.SYNOPSIS
    Ejecuta un Test Plan de Apache JMeter en modo CLI (Non-GUI) y genera el Dashboard HTML (APDEX/p95).
.EXAMPLE
    .\perf\run-jmeter.ps1 -TestPlan .\perf\plan.jmx -HostName "staging.miapp.com" -Threads 50 -Loops 20
#>
param(
    [Parameter(Mandatory = $true)]
    [string]$TestPlan,

    [string]$HostName = "localhost",
    [int]$Port = 8080,
    [int]$Threads = 10,
    [int]$RampUp = 10,
    [int]$Loops = 20,
    [string]$OutputDir = "perf/results"
)

if (-not (Get-Command jmeter -ErrorAction SilentlyContinue)) {
    Write-Error "No se encontro 'jmeter' en el PATH. Agrega JMETER_HOME\bin al PATH."
    exit 1
}

if (-not (Test-Path $TestPlan)) {
    Write-Error "No existe el Test Plan: $TestPlan"
    exit 1
}

$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$runDir = Join-Path $OutputDir "run_$timestamp"
$jtlFile = Join-Path $runDir "resultados.jtl"
$logFile = Join-Path $runDir "jmeter.log"
$htmlDir = Join-Path $runDir "report_html"

New-Item -ItemType Directory -Path $runDir -Force | Out-Null

Write-Host "Iniciando prueba JMeter CLI (Non-GUI)..." -ForegroundColor Cyan
Write-Host "  Plan: $TestPlan | Host: ${HostName}:${Port} | Hilos: $Threads | Ramp-Up: ${RampUp}s | Loops: $Loops"

jmeter -n `
    -t $TestPlan `
    -l $jtlFile `
    -j $logFile `
    -e -o $htmlDir `
    -f `
    -Jhost=$HostName `
    -Jport=$Port `
    -Jthreads=$Threads `
    -Jrampup=$RampUp `
    -Jloops=$Loops

if ($LASTEXITCODE -ne 0) {
    Write-Error "JMeter finalizo con codigo de error $LASTEXITCODE. Revisa $logFile"
    exit $LASTEXITCODE
}

Write-Host "Prueba completada. Dashboard HTML generado en: $htmlDir\index.html" -ForegroundColor Green
