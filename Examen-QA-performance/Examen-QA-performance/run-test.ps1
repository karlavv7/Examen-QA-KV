<#
    run-test.ps1 - Ejecuta la prueba de carga de login (fakestoreapi.com) en modo no-GUI,
    genera el reporte HTML automaticamente (-e) y muestra el resumen de metricas.

    Uso:
        .\run-test.ps1                          (en Windows lo normal es doble clic en run-test.cmd)
        .\run-test.ps1 -SetupOnly               solo verifica/prepara Java y JMeter (descarga si faltan)
        .\run-test.ps1 -JMeterHome "C:\ruta\apache-jmeter-5.6.3"
        .\run-test.ps1 -JavaHome "C:\ruta\jdk-21"
        .\run-test.ps1 -FailOnCriteria          codigo de salida 1 si algun criterio no se cumple

    Requisitos:
        - Windows con PowerShell 5.1 o superior (incluido en Windows 10/11).
        - Apache JMeter 5.6.3 y Java: si no estan instalados, el script los descarga
          y descomprime en la carpeta tools\ del proyecto (con verificacion de checksum).
#>
[CmdletBinding()]
param(
    [string]$JMeterHome = $env:JMETER_HOME,
    [string]$JavaHome,
    [string]$DataFile,
    [string]$ResultFile,
    [string]$ReportDir,
    [string]$ToolsDir,
    [switch]$SetupOnly,
    # Si se indica, el script termina con codigo 1 cuando algun criterio de aceptacion no se cumple (util en CI).
    [switch]$FailOnCriteria
)

$ErrorActionPreference = 'Stop'
$JMETER_VERSION = '5.6.3'
$JAVA_MAJOR     = '21'

$root = $PSScriptRoot
$jmx  = Join-Path $root 'scripts\login-test.jmx'

if (-not $DataFile)   { $DataFile   = Join-Path $root 'data\usuarios.csv' }
if (-not $ResultFile) { $ResultFile = Join-Path $root 'results\login-load-test.jtl' }
if (-not $ReportDir)  { $ReportDir  = Join-Path $root 'results\html-report' }
if (-not $ToolsDir)   { $ToolsDir   = Join-Path $root 'tools' }

function Enable-Tls12 {
    try {
        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    } catch { }
}

function Get-JavaInfo {
    param([string]$JavaExe)
    if (-not $JavaExe -or -not (Test-Path $JavaExe)) { return $null }
    $prev = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    $out = @()
    try { $out = @(& $JavaExe -version 2>&1 | ForEach-Object { "$_" }) } catch { $out = @() }
    $code = $LASTEXITCODE
    $ErrorActionPreference = $prev
    if ($code -ne 0 -or $out.Count -eq 0) { return $null }
    $line = $out | Where-Object { $_ -match 'version "' } | Select-Object -First 1
    if (-not $line) { return $null }
    $ver = 'desconocida'
    if ($line -match 'version "([^"]+)"') { $ver = $Matches[1] }
    $homeDir = Split-Path -Parent (Split-Path -Parent $JavaExe)
    return [pscustomobject]@{ Path = $JavaExe; Version = $ver; Home = $homeDir; VersionLine = $line.Trim() }
}

function Find-Java {
    param([string]$HomePath, [string]$Tools)
    # 1) Ruta indicada explicitamente con -JavaHome
    if ($HomePath) {
        $candidate = Join-Path $HomePath 'bin\java.exe'
        if (-not (Test-Path $candidate)) { $candidate = Join-Path $HomePath 'java.exe' }
        if (-not (Test-Path $candidate)) { throw "No se encontro java.exe en '$HomePath'. Revise -JavaHome." }
        $info = Get-JavaInfo -JavaExe (Resolve-Path $candidate).Path
        if (-not $info) { throw "El Java indicado en -JavaHome no funciona: $candidate" }
        return $info
    }
    # 2) Java en el PATH
    $cmd = Get-Command 'java.exe' -ErrorAction SilentlyContinue
    if (-not $cmd) { $cmd = Get-Command 'java' -ErrorAction SilentlyContinue }
    if ($cmd -and $cmd.Source) {
        $info = Get-JavaInfo -JavaExe $cmd.Source
        if ($info) { return $info }
    }
    # 3) Instalaciones habituales de Java en Windows
    $patterns = @()
    if ($env:ProgramFiles) {
        $patterns += @(
            "$env:ProgramFiles\Eclipse Adoptium\*\bin\java.exe",
            "$env:ProgramFiles\Java\*\bin\java.exe",
            "$env:ProgramFiles\Microsoft\jdk*\bin\java.exe",
            "$env:ProgramFiles\Zulu\*\bin\java.exe",
            "$env:ProgramFiles\Amazon Corretto\*\bin\java.exe",
            "$env:ProgramFiles\BellSoft\*\bin\java.exe",
            "$env:ProgramFiles\Android\Android Studio\jbr\bin\java.exe"
        )
    }
    if (${env:ProgramFiles(x86)}) { $patterns += "${env:ProgramFiles(x86)}\Java\*\bin\java.exe" }
    if ($env:LOCALAPPDATA) { $patterns += "$env:LOCALAPPDATA\Programs\Eclipse Adoptium\*\bin\java.exe" }
    if ($env:USERPROFILE)  { $patterns += "$env:USERPROFILE\.jdks\*\bin\java.exe" }
    foreach ($pattern in $patterns) {
        $hits = @(Get-ChildItem -Path $pattern -ErrorAction SilentlyContinue | Sort-Object FullName -Descending)
        foreach ($hit in $hits) {
            $info = Get-JavaInfo -JavaExe $hit.FullName
            if ($info) { return $info }
        }
    }
    # 4) Java descargado previamente por este script en tools\java
    $local = @(Get-ChildItem -Path (Join-Path $Tools 'java\*\bin\java.exe') -ErrorAction SilentlyContinue | Sort-Object FullName -Descending)
    foreach ($hit in $local) {
        $info = Get-JavaInfo -JavaExe $hit.FullName
        if ($info) { return $info }
    }
    return $null
}

function Install-JavaJre {
    param([string]$Tools, [string]$Major)
    $arch = 'x64'
    if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') { $arch = 'aarch64' }
    elseif ($env:PROCESSOR_ARCHITECTURE -eq 'x86') { $arch = 'x86' }
    $api = "https://api.adoptium.net/v3/assets/latest/$Major/hotspot?architecture=$arch&image_type=jre&os=windows&vendor=eclipse"

    Write-Host "No se encontro Java en el equipo. Se descargara Eclipse Temurin JRE $Major (~50 MB) automaticamente."
    New-Item -ItemType Directory -Force -Path $Tools | Out-Null
    Enable-Tls12
    $zip = Join-Path $Tools 'jre-temurin.zip'
    $sha = $null
    $prevPref = $ProgressPreference
    $ProgressPreference = 'SilentlyContinue'
    try {
        try {
            $resp = Invoke-WebRequest -Uri $api -UseBasicParsing -TimeoutSec 60
            $assets = @($resp.Content | ConvertFrom-Json)
            if ($assets.Count -eq 0 -or -not $assets[0].binary.package.link) {
                throw "La API de Adoptium no devolvio un paquete para este equipo."
            }
            $pkg = $assets[0].binary.package
            $sha = $pkg.checksum
            Write-Host "Origen: $($pkg.link)"
            Invoke-WebRequest -Uri $pkg.link -OutFile $zip -UseBasicParsing -TimeoutSec 900
        } catch {
            throw "No se pudo descargar Java automaticamente ($($_.Exception.Message)). Instale Java 21 (por ejemplo Eclipse Temurin desde https://adoptium.net/temurin/releases/?version=21), abra una consola nueva y vuelva a ejecutar run-test.cmd."
        }
    } finally {
        $ProgressPreference = $prevPref
    }

    $actual = (Get-FileHash -Path $zip -Algorithm SHA256).Hash
    if ($sha -and ($actual.ToLower() -ne "$sha".ToLower())) {
        Remove-Item $zip -Force -ErrorAction SilentlyContinue
        throw "El checksum SHA-256 del JRE descargado no coincide con el publicado por Adoptium. Descarga abortada."
    }
    if ($sha) { Write-Host "Checksum SHA-256 del JRE verificado." }

    $dest = Join-Path $Tools 'java'
    if (Test-Path $dest) { Remove-Item $dest -Recurse -Force }
    Write-Host "Descomprimiendo JRE en $dest ..."
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    [System.IO.Compression.ZipFile]::ExtractToDirectory($zip, $dest)
    Remove-Item $zip -Force -ErrorAction SilentlyContinue

    $hits = @(Get-ChildItem -Path (Join-Path $dest '*\bin\java.exe') -ErrorAction SilentlyContinue)
    if ($hits.Count -eq 0) { throw "El JRE se descargo pero no se encontro java.exe en $dest" }
    $info = Get-JavaInfo -JavaExe $hits[0].FullName
    if (-not $info) { throw "El JRE descargado en $dest no responde a -version." }
    return $info
}

function Find-JMeterBat {
    param([string]$HomePath, [string]$Root, [string]$Tools)
    # 1) Ruta indicada explicitamente con -JMeterHome
    if ($HomePath) {
        foreach ($candidate in @((Join-Path $HomePath 'bin\jmeter.bat'), (Join-Path $HomePath 'jmeter.bat'))) {
            if (Test-Path $candidate) { return (Resolve-Path $candidate).Path }
        }
        throw "No se encontro jmeter.bat en '$HomePath'. Revise -JMeterHome."
    }
    # 2) Variable de entorno JMETER_HOME
    if ($env:JMETER_HOME) {
        foreach ($candidate in @((Join-Path $env:JMETER_HOME 'bin\jmeter.bat'), (Join-Path $env:JMETER_HOME 'jmeter.bat'))) {
            if (Test-Path $candidate) { return (Resolve-Path $candidate).Path }
        }
    }
    # 3) JMeter en el PATH
    $cmd = Get-Command 'jmeter.bat' -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    # 4) Busqueda automatica en ubicaciones habituales (hasta 2 niveles)
    $bases = @(
        $Tools, $Root, (Join-Path $Root 'jmeter'),
        $env:USERPROFILE, (Join-Path $env:USERPROFILE 'Downloads'), (Join-Path $env:USERPROFILE 'Desktop'),
        'C:\tools', 'C:\apache-jmeter', 'C:\Program Files', ${env:ProgramFiles(x86)},
        (Join-Path $env:LOCALAPPDATA 'Programs'), 'C:\'
    )
    $patterns = @(
        'apache-jmeter-*\bin\jmeter.bat', 'apache-jmeter-*\apache-jmeter-*\bin\jmeter.bat',
        'jmeter-*\bin\jmeter.bat', 'jmeter-*\jmeter-*\bin\jmeter.bat'
    )
    foreach ($base in $bases) {
        if (-not $base -or -not (Test-Path $base)) { continue }
        foreach ($pattern in $patterns) {
            $hits = @(Get-ChildItem -Path (Join-Path $base $pattern) -ErrorAction SilentlyContinue | Sort-Object FullName -Descending)
            if ($hits.Count -gt 0) { return $hits[0].FullName }
        }
    }
    return $null
}

function Install-JMeter {
    param([string]$Tools, [string]$Version)
    $url = "https://archive.apache.org/dist/jmeter/binaries/apache-jmeter-$Version.zip"
    $zip = Join-Path $Tools "apache-jmeter-$Version.zip"
    $dir = Join-Path $Tools "apache-jmeter-$Version"
    $bat = Join-Path $dir 'bin\jmeter.bat'

    Write-Host "Apache JMeter $Version no esta instalado en este equipo. Se descargara automaticamente (~90 MB)."
    Write-Host "Origen: $url"
    New-Item -ItemType Directory -Force -Path $Tools | Out-Null
    Enable-Tls12
    $prevPref = $ProgressPreference
    $ProgressPreference = 'SilentlyContinue'
    $shaTxt = $null
    try {
        try {
            Invoke-WebRequest -Uri $url -OutFile $zip -UseBasicParsing -TimeoutSec 900
        } catch {
            throw "No se pudo descargar Apache JMeter ($($_.Exception.Message)). Revise la conexion a Internet o descarguelo manualmente desde $url y ejecute: run-test.cmd `"C:\ruta\apache-jmeter-$Version`"."
        }
        try {
            $shaTxt = (Invoke-WebRequest -Uri "$url.sha512" -UseBasicParsing -TimeoutSec 60).Content
        } catch {
            $shaTxt = $null
        }
    } finally {
        $ProgressPreference = $prevPref
    }

    if ($shaTxt) {
        $expected = (($shaTxt -split '\s+') | Where-Object { $_ -match '^[0-9a-fA-F]{128}$' } | Select-Object -First 1)
        $actual = (Get-FileHash -Path $zip -Algorithm SHA512).Hash
        if (-not $expected -or ($actual.ToLower() -ne $expected.ToLower())) {
            Remove-Item $zip -Force -ErrorAction SilentlyContinue
            throw "El checksum SHA-512 de JMeter no coincide con el oficial de Apache. Descarga abortada."
        }
        Write-Host "Checksum SHA-512 de JMeter verificado."
    } else {
        Write-Warning "No se pudo obtener el checksum SHA-512 oficial de Apache; se continua sin verificarlo."
    }

    if (Test-Path $dir) { Remove-Item $dir -Recurse -Force }
    Write-Host "Descomprimiendo JMeter en $Tools ..."
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    [System.IO.Compression.ZipFile]::ExtractToDirectory($zip, $Tools)
    Remove-Item $zip -Force -ErrorAction SilentlyContinue
    if (-not (Test-Path $bat)) { throw "La descarga termino pero no se encontro $bat" }
    return (Resolve-Path $bat).Path
}

# ---------------------------------------------------------------------------
# 0) Comprobaciones previas: Java y JMeter (descarga automatica si faltan)
# ---------------------------------------------------------------------------
$javaInfo = Find-Java -HomePath $JavaHome -Tools $ToolsDir
if (-not $javaInfo) {
    $javaInfo = Install-JavaJre -Tools $ToolsDir -Major $JAVA_MAJOR
    Write-Host ""
}

$jmeter = Find-JMeterBat -HomePath $JMeterHome -Root $root -Tools $ToolsDir
if (-not $jmeter) {
    $jmeter = Install-JMeter -Tools $ToolsDir -Version $JMETER_VERSION
    Write-Host ""
}

# jmeter.bat invoca "java" del PATH: se antepone el Java seleccionado y se ajusta JAVA_HOME.
$javaBin = Split-Path -Parent $javaInfo.Path
$env:JAVA_HOME = $javaInfo.Home
$env:PATH = "$javaBin;$env:PATH"

if ($SetupOnly) {
    Write-Host "Java   : $($javaInfo.VersionLine)  [$($javaInfo.Path)]"
    Write-Host "JMeter : $jmeter"
    Write-Host "Todo listo para ejecutar la prueba (run-test.cmd)."
    exit 0
}

foreach ($f in @($jmx, $DataFile)) {
    if (-not (Test-Path $f)) { throw "No existe el archivo requerido: $f" }
}

New-Item -ItemType Directory -Force -Path (Split-Path -Parent $ResultFile) | Out-Null

# JMeter agrega resultados al JTL existente: se elimina para no mezclar ejecuciones.
if (Test-Path $ResultFile) { Remove-Item $ResultFile -Force }
if (Test-Path $ReportDir)  { Remove-Item $ReportDir -Recurse -Force }

$dataArg   = (Resolve-Path $DataFile).Path -replace '\\', '/'
$resultArg = $ResultFile -replace '\\', '/'

Write-Host "Java        : $($javaInfo.VersionLine)"
Write-Host "JMeter      : $jmeter"
Write-Host "Plan        : $jmx"
Write-Host "Datos       : $dataArg"
Write-Host "Resultados  : $resultArg"
Write-Host ""

Write-Host "== 1/2 Ejecutando prueba de carga (60 s, 20 TPS objetivo) y generando el reporte HTML =="
Write-Host "(tarda ~1 minuto; el reporte se genera automaticamente al finalizar)"
# -n no-GUI | -t plan | -l JTL | -e genera el dashboard al terminar | -o carpeta del dashboard | -j log
& $jmeter -n -t $jmx "-JdataFile=$dataArg" -l $resultArg -e -o $ReportDir -j (Join-Path $root 'results\jmeter-run.log')
if ($LASTEXITCODE -ne 0) { throw "La ejecucion de JMeter fallo (exit code $LASTEXITCODE). Revise results\jmeter-run.log" }

if (-not (Test-Path $ResultFile)) { throw "JMeter no genero el archivo de resultados: $ResultFile" }
if ((Get-Content $ResultFile | Measure-Object -Line).Lines -le 1) {
    throw "El JTL quedo vacio: las peticiones no se ejecutaron (revise la conexion a Internet y results\jmeter-run.log)."
}
if (-not (Test-Path (Join-Path $ReportDir 'index.html'))) {
    throw "JMeter no genero el reporte HTML en $ReportDir. Revise results\jmeter-run.log"
}

Write-Host ""
Write-Host "== 2/2 Resumen de metricas =="
$analyze = Join-Path $root 'scripts\analyze-results.ps1'
$psArgs = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $analyze, '-ResultFile', $ResultFile, '-SaveSummary')
if ($FailOnCriteria) { $psArgs += '-FailOnCriteria' }
& powershell @psArgs
$gateExit = $LASTEXITCODE

Write-Host ""
Write-Host "Reporte HTML: $(Join-Path $ReportDir 'index.html')"

if ($FailOnCriteria -and $gateExit -ne 0) {
    Write-Host "Los criterios de aceptacion NO se cumplen (TPS >= 20, max <= 1500 ms, error < 3 %)."
    exit 1
}
