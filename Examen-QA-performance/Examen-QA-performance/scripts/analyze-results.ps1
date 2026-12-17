<#
    analyze-results.ps1 - Calcula las metricas del JTL y evalua los criterios del enunciado.

    Uso:
        .\scripts\analyze-results.ps1
        .\scripts\analyze-results.ps1 -ResultFile results\login-load-test.jtl
#>
[CmdletBinding()]
param(
    [string]$ResultFile,
    [switch]$SaveSummary,
    [switch]$FailOnCriteria
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
if (-not $ResultFile) { $ResultFile = Join-Path $root 'results\login-load-test.jtl' }
if (-not (Test-Path $ResultFile)) { throw "No existe el archivo JTL: $ResultFile" }

$rows = Import-Csv $ResultFile
if (-not $rows -or $rows.Count -eq 0) { throw "El JTL no contiene muestras: $ResultFile" }

$total    = $rows.Count
$failed   = @($rows | Where-Object { $_.success -ne 'true' })
$errorPct = 100.0 * $failed.Count / $total

$elapsed = @($rows | ForEach-Object { [double]$_.elapsed } | Sort-Object)
$avg     = ($elapsed | Measure-Object -Average).Average
$min     = ($elapsed | Measure-Object -Minimum).Minimum
$max     = ($elapsed | Measure-Object -Maximum).Maximum

# Mismo metodo que el reporte HTML de JMeter: posicion = p/100 * (n + 1) con interpolacion lineal
function Get-Percentile {
    param([double[]]$Sorted, [double]$P)
    $n = $Sorted.Count
    $pos = ($P / 100.0) * ($n + 1)
    if ($pos -le 1) { return $Sorted[0] }
    if ($pos -ge $n) { return $Sorted[$n - 1] }
    $lower = $Sorted[[int][math]::Floor($pos) - 1]
    $upper = $Sorted[[int][math]::Floor($pos)]
    return $lower + ($pos - [math]::Floor($pos)) * ($upper - $lower)
}

$median = Get-Percentile -Sorted $elapsed -P 50
$p90 = Get-Percentile -Sorted $elapsed -P 90
$p95 = Get-Percentile -Sorted $elapsed -P 95
$p99 = Get-Percentile -Sorted $elapsed -P 99

$start = ($rows | ForEach-Object { [int64]$_.timeStamp } | Measure-Object -Minimum).Minimum
$end   = ($rows | ForEach-Object { [int64]$_.timeStamp + [double]$_.elapsed } | Measure-Object -Maximum).Maximum
$durationSec = ($end - $start) / 1000.0
$tps = $total / $durationSec

$overLimit = @($rows | Where-Object { [double]$_.elapsed -gt 1500 })
$codes     = $rows | Group-Object responseCode | Sort-Object Name |
             ForEach-Object { "$($_.Name) x$($_.Count)" }

$rowsPerSecond = $rows | Group-Object { [int]([math]::Floor(([int64]$_.timeStamp - $start) / 1000.0)) } |
                 Sort-Object { [int]$_.Name } |
                 ForEach-Object { [pscustomobject]@{ Seg = [int]$_.Name; Peticiones = $_.Count } }

$minSeg = ($rowsPerSecond | Measure-Object -Property Peticiones -Minimum).Minimum
$maxSeg = ($rowsPerSecond | Measure-Object -Property Peticiones -Maximum).Maximum

$critTps   = $tps -ge 20
$critTime  = ($overLimit.Count -eq 0)
$critError = ($errorPct -lt 3.0)

function Mark([bool]$ok) { if ($ok) { 'CUMPLE' } else { 'NO CUMPLE' } }

$out = @()
$out += 'RESUMEN DE METRICAS - PRUEBA DE CARGA LOGIN (fakestoreapi.com)'
$out += '=================================================================='
$out += "Archivo JTL          : $ResultFile"
$out += ("Fecha de ejecucion   : " + [DateTimeOffset]::FromUnixTimeMilliseconds($start).LocalDateTime.ToString('yyyy-MM-dd HH:mm:ss'))
$out += "Total de peticiones  : $total"
$out += ("Duracion efectiva    : {0:N2} s" -f $durationSec)
$out += ("Throughput (TPS)     : {0:N2}" -f $tps)
$out += ''
$out += 'Tiempos de respuesta (ms)'
$out += ("  Promedio           : {0:N0}" -f $avg)
$out += ("  Mediana (p50)      : {0:N0}" -f $median)
$out += ("  p90                : {0:N0}" -f $p90)
$out += ("  p95                : {0:N0}" -f $p95)
$out += ("  p99                : {0:N0}" -f $p99)
$out += ("  Minimo             : {0:N0}" -f $min)
$out += ("  Maximo             : {0:N0}" -f $max)
$out += ''
$out += 'Errores'
$out += "  Peticiones fallidas: $($failed.Count)"
$out += ("  Tasa de error      : {0:N2} %" -f $errorPct)
$out += "  Codigos HTTP       : $($codes -join ', ')"
$out += ("  Peticiones > 1500 ms: {0}" -f $overLimit.Count)
$out += ''
$out += 'Estabilidad (peticiones por segundo)'
$out += ("  Minimo/maximo por segundo: {0}/{1}" -f $minSeg, $maxSeg)
$out += ''
$out += 'Evaluacion de criterios'
$out += ("  TPS >= 20                  : {0}  ({1:N2} TPS)" -f (Mark $critTps), $tps)
$out += ("  Tiempo de respuesta <= 1.5 s: {0}  (maximo {1:N0} ms, p99 {2:N0} ms)" -f (Mark $critTime), $max, $p99)
$out += ("  Tasa de error < 3 %         : {0}  ({1:N2} %)" -f (Mark $critError), $errorPct)
$out += ''
$out += ("RESULTADO GLOBAL: " + $(if ($critTps -and $critTime -and $critError) { 'LOS TRES CRITERIOS SE CUMPLEN' } else { 'NO SE CUMPLEN TODOS LOS CRITERIOS' }))

$out | ForEach-Object { Write-Host $_ }

if ($SaveSummary) {
    $target = Join-Path $root 'results\resumen-metricas.txt'
    $out | Set-Content -Path $target -Encoding UTF8
    Write-Host ""
    Write-Host "Resumen guardado en: $target"
}

# Gate opcional para CI: codigo de salida 1 si algun criterio no se cumple.
# Nota: la tasa de error (< 3 %) es un criterio agregado que JMeter no puede
# evaluar con una assertion por muestra; se valida aqui, sobre el total del JTL.
if ($FailOnCriteria) {
    if ($critTps -and $critTime -and $critError) { exit 0 } else { exit 1 }
}
