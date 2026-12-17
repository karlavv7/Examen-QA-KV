@login @outline @csv
Feature: Inicio de sesion (login) en DemoBlaze - https://api.demoblaze.com/login

  Background:
    # Definimos la URL base que viene de karate-config.js
    * url baseUrl

  Scenario Outline: Inicio de sesion - <caso>
    # 1. Creamos un usuario único para que esta prueba no dependa de otras
    * def timestamp = new Date().getTime()
    * def aleatorio = Math.floor(Math.random() * 1000)
    * def usuario = 'karate_qa_' + caso + '_' + timestamp + '_' + aleatorio
    * print 'Usuario generado:', usuario

    # 2. Precondición: registramos el usuario antes de intentar hacer login
    #    Usamos claveRegistro para crear la cuenta y luego claveLogin para probar el ingreso
    * def datosRegistro = { usuario: '#(usuario)', clave: '#(claveRegistro)', baseUrl: '#(baseUrl)' }
    * call read('classpath:helpers/crear-usuario.feature') datosRegistro

    # 3. Petición HTTP al endpoint /login
    Given path 'login'
    And request { username: '#(usuario)', password: '#(claveLogin)' }
   
    # Si la API falla temporalmente (502, 503 o 504), Karate vuelve a intentar
    And retry until responseStatus != 502 && responseStatus != 503 && responseStatus != 504
    When method post
    Then status 200

    # 4. Obtenemos el valor real que respondió la API según el tipo de caso
    * def obtenido = ''
    * if (campo == 'cuerpo') obtenido = response.trim()
    * if (campo != 'cuerpo') obtenido = response.errorMessage

    # 5. Preparamos el valor esperado
    #    Si el CSV trae la palabra <base64>, armamos una expresión regular para validar cualquier token válido
    * def esperadoFinal = esperado
    * if (esperado.indexOf('<base64>') >= 0) esperadoFinal = '#regex ^"' + esperado.replace('<base64>', '[A-Za-z0-9+/=]+') + '"$'

    # 6. Validación final
    And match obtenido == esperadoFinal
    * print 'Resultado del caso [' + caso + ']:', response

    Examples:
      | read('classpath:data/login-casos.csv') |