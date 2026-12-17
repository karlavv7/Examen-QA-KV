@echo off
rem run-test.cmd - Ejecuta la prueba de carga de login (fakestoreapi.com) en Windows.
rem Genera el reporte HTML automaticamente al finalizar y muestra el resumen de metricas.
rem Si Apache JMeter 5.6.3 no esta instalado en el equipo, lo descarga solo en tools\.
rem
rem Uso:
rem   run-test.cmd                                ejecuta la prueba (lo normal: doble clic)
rem   run-test.cmd --setup                        solo verifica Java y JMeter (descarga JMeter si falta), sin ejecutar
rem   run-test.cmd "C:\ruta\apache-jmeter-5.6.3"  usa un JMeter ya instalado en esa ruta
rem   run-test.cmd --fail-on-criteria             devuelve codigo 1 si algun criterio no se cumple (CI)
setlocal
set "A1=%~1"
set "A2=%~2"
set "JMETER_DIR="
set "EXTRA="
if not "%A1%"=="" if not "%A1:~0,2%"=="--" set "JMETER_DIR=%A1%"
if /I "%A1%"=="--setup" set "EXTRA=-SetupOnly"
if /I "%A1%"=="--fail-on-criteria" set "EXTRA=-FailOnCriteria"
if /I "%A2%"=="--fail-on-criteria" set "EXTRA=%EXTRA% -FailOnCriteria"

if defined JMETER_DIR (
    powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run-test.ps1" -JMeterHome "%JMETER_DIR%" %EXTRA%
) else (
    powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run-test.ps1" %EXTRA%
)
set "RC=%ERRORLEVEL%"
echo.
if not "%RC%"=="0" (
    echo La ejecucion termino con codigo %RC%.
) else (
    echo Ejecucion completada correctamente.
)

rem Pausa solo si se ejecuto con doble clic (evita que la ventana se cierre al terminar)
echo %CMDCMDLINE% | find /I "/c" >nul && pause
exit /b %RC%
