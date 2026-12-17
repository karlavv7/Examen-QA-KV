 EXAMEN QA - PRUEBAS DE API REST CON KARATE (DEMOBLAZE)
 Servicios probados: /signup y /login

1. DE QUE SE TRATA ESTE PROYECTO

Este proyecto automatiza pruebas de los servicios de registro (signup)
e inicio de sesion (login) de la tienda de practica DemoBlaze
(https://api.demoblaze.com).

Se armo con:
- Java 21
- Karate 1.4.1
- Gradle 9.3.1 (ya trae el wrapper incluido, no hay que instalarlo)

Se cubren exactamente los 4 casos que pedia el examen:
  1. Registrar un usuario nuevo (/signup)
  2. Intentar registrar un usuario que ya existe (/signup)
  3. Iniciar sesion con usuario y contrasena correctos (/login)
  4. Iniciar sesion con contrasena incorrecta (/login)

Para no repetir codigo, use 2 archivos .feature (uno para signup y
otro para login) con Scenario Outline leyendo los datos desde archivos
CSV. En total corren 4 escenarios.

Sobre el idioma:
Todo lo que pude escribir en espanol esta en espanol (nombres de los
casos, variables, columnas de los CSV, comentarios y esta guia). Deje
en ingles solo lo que exige la herramienta o la API:
- Carpetas y archivos estandar: features, helpers, data, runners,
  RunAllTests.java, baseUrl, etc.
- Palabras clave de Karate/Gherkin (Feature, Scenario Outline, Given,
  When, Then, And, Examples, read), porque el motor solo las entiende
  en ingles.
- Nombres de campos y mensajes exactos que devuelve la API (username,
  password, errorMessage, "This user already exist.", "Wrong password."
  y el prefijo "Auth_token: ").


2. QUE NECESITAS PARA CORRERLO

- Tener instalado JDK 21 (importante: Karate 1.4.x usa GraalJS 22.3,
  que no funciona con Java 22 ni superiores; el build ya fuerza Java 21).
- Tener internet, porque las pruebas le pegan a la API publica de
  DemoBlaze.

Ejecuta:
.\gradlew.bat clean test o ./gradlew.bat clean test


3. COMO ESTA ORGANIZADO EL PROYECTO

  build.gradle / settings.gradle   Configuracion del proyecto y Karate
  gradlew / gradlew.bat            Script para correr Gradle 9.3.1

  src/test/java/karate-config.js   Configuracion global (URL base,
                                   cabeceras, timeouts y reintentos)

  src/test/java/data/
    signup-casos.csv               Datos de los casos 1 y 2
    login-casos.csv                Datos de los casos 3 y 4

  src/test/java/helpers/
    crear-usuario.feature          Ayudante reutilizable para crear un
                                   usuario antes de probar (tiene @ignore)

  src/test/java/features/
    signup.feature                 Pruebas de registro (@signup)
    login.feature                  Pruebas de login (@login)

  src/test/java/runners/
    RunAllTests.java               Clase JUnit 5 que lanza los tests

  build/karate-reports/            Reporte HTML de Karate
  build/reports/tests/test/        Reporte HTML de Gradle/JUnit
  reports/kar