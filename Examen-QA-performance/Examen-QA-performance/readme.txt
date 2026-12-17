PRUEBA DE CARGA - SERVICIO DE LOGIN (fakestoreapi.com)
Ejercicio 1 - Performance QA con Apache JMeter


1. ¿DE QUÉ TRATA?

Prueba de carga al endpoint POST https://fakestoreapi.com/auth/login de
FakeStoreAPI. Se simulan 50 usuarios virtuales durante 60 segundos (con una
rampa de incorporación de 10 s) que inician sesión con las 5 credenciales del
archivo data/usuarios.csv, a un ritmo objetivo de 20 peticiones por segundo.

Criterios de aceptación:
  - Throughput         : al menos 20 TPS.
  - Tiempo de respuesta: máximo 1,5 s (1500 ms) por petición.
  - Tasa de error      : menor al 3 % del total de peticiones.

En cada petición se valida que el código HTTP sea 2xx, que la respuesta sea
JSON con el campo $.token presente y no vacío, y que la duración sea <= 1500 ms.
La tasa de error se evalúa sobre el total al finalizar la prueba.

2. CÓMO EJECUTARLO

Herramientas y requisitos:
  - Windows 10 u 11 y conexión a Internet (la prueba hace ~1200 peticiones
    HTTPS reales a una API pública).
  - Apache JMeter 5.6.3 y Java 21. No hace falta tenerlos instalados: si
    faltan, el script los descarga automáticamente en la carpeta tools\ del
    proyecto y verifica su checksum oficial (SHA-512 para JMeter, SHA-256 para
    Java). La primera ejecución puede tardar unos minutos mientras descarga.

PASO 1. Obtener el proyecto (descargar el ZIP o clonar el repositorio) y abrir
        la carpeta que contiene run-test.cmd.
PASO 2. Doble clic en: run-test.cmd
        Ejecuta la prueba (~1 minuto), genera el reporte HTML y muestra el
        resumen de métricas. Al terminar la ventana queda abierta hasta
        presionar una tecla (es normal).
PASO 3. Abrir el reporte en el navegador (doble clic):
        results\html-report\index.html

Opciones: run-test.cmd --setup (solo verifica/descarga las herramientas) y
run-test.cmd --fail-on-criteria (devuelve código 1 si algún criterio falla).

3. RESULTADO DE LA EJECUCIÓN INCLUIDA

La evidencia en results\ corresponde a una ejecución real de 60 segundos:
1.212 peticiones, 20,16 TPS, promedio 308 ms, p99 489 ms, máximo 1.103 ms,
0 errores (0,00 %) y todas las respuestas HTTP 201 Created.

  TPS >= 20                    : CUMPLE  (20,16 TPS)
  Tiempo de respuesta <= 1,5 s : CUMPLE  (máximo 1.103 ms, p99 489 ms)
  Tasa de error < 3 %          : CUMPLE  (0,00 %)

  RESULTADO GLOBAL: LOS TRES CRITERIOS SE CUMPLEN

Nota: al volver a ejecutar se sobrescriben los archivos de results\. La API es
pública, por lo que los tiempos pueden variar entre corridas. El análisis
completo y las conclusiones están en conclusiones.txt.

4. CONTENIDO DEL PROYECTO

  run-test.cmd / run-test.ps1    Ejecutan la prueba y generan el reporte.
  scripts/login-test.jmx         Plan de prueba de JMeter.
  scripts/analyze-results.ps1    Calcula las métricas y evalúa los criterios.
  data/usuarios.csv              5 credenciales de login (user,passwd).
  results/login-load-test.jtl    Resultados de la ejecución de referencia.
  results/resumen-metricas.txt   Resumen numérico de la ejecución.
  results/html-report/           Dashboard HTML de JMeter (abrir index.html).
  conclusiones.txt               Hallazgos y conclusiones.
