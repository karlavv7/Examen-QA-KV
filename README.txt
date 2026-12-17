EXAMEN E2E

Autora: Karla Vivas
Sitio de prueba: https://www.demoblaze.com/

DESCRIPCIÓN
Suite de pruebas automatizadas End-to-End (E2E) para el flujo de compra en Demoblaze utilizando Serenity BDD con el patron Screenplay, Cucumber y Maven. Los datos de prueba se gestionan desde un archivo CSV para ejecutar multiples escenarios sin duplicar logica.

TECNOLOGÍAS Y HERRAMIENTAS
- Java 21
- Maven
- Serenity BDD 5.3.8 (patrón Screenplay)
- Cucumber 7.34.2
- WebDriverManager / Selenium

ESTRUCTURA DEL PROYECTO (REFERENCIA)

- src/test/resources/features : escenarios Gherkin y archivos de datos (CSV)
- src/test/java/.../tasks : tareas de negocio del flujo de compra
- src/test/java/.../interactions : interacciones de bajo nivel (por ejemplo, manejo de alertas)
- src/test/java/.../userinterfaces : localizadores (Target)
- src/test/java/.../questions : consultas para validaciones/aserciones
- src/test/java/.../models : modelos de datos y utilidades de lectura CSV
- src/test/java/.../runners : runners de ejecucion de Cucumber/Serenity

REQUISITOS PREVIOS

- JDK y Maven instalados y configurados en el PATH.
- Google Chrome
- Conexión a internet

COMO EJECUTAR LAS PRUEBAS

Desde la raíz del proyecto, ejecuta:

  .\mvnw.cmd clean verify o ./mvnw.cmd clean verify

REPORTES

Al finalizar la ejecución, los reportes generados se muestran en el directorio target/:

- Reporte de Serenity: target/site/serenity/index.html
- Reportes de Cucumber y JUnit/Failsafe: dentro de target/site/serenity/ y target/surefire-reports/ 
o target/failsafe-reports/ (según configuracion del pom.xml).
