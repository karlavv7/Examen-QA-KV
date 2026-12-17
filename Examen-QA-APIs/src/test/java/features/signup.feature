@signup @outline @csv
Feature: Servicio de registro (signup) en DemoBlaze - https://api.demoblaze.com/signup

  Background:
    # Definimos la URL base que viene de karate-config.js
    * url baseUrl

  Scenario Outline: Registro - <caso>
    # 1. Generamos un usuario único para que no choque con pruebas anteriores
    * def timestamp = new Date().getTime()
    * def aleatorio = Math.floor(Math.random() * 1000)
    * def usuario = 'karate_qa_' + caso + '_' + timestamp + '_' + aleatorio
    * print 'Usuario generado:', usuario

    # 2. Precondición opcional: si el CSV indica registrar = 'true', creamos el usuario antes
    #    (esto sirve para probar casos como intentar registrar un usuario que ya existe)
    * def debeRegistrar = '' + registrar
    * def datosRegistro = { usuario: '#(usuario)', clave: '#(clave)', baseUrl: '#(baseUrl)' }
    * if (debeRegistrar == 'true') karate.call('classpath:helpers/crear-usuario.feature', datosRegistro)

    # 3. Petición HTTP al endpoint /signup
    Given path 'signup'
    And request { username: '#(usuario)', password: '#(clave)' }
    # Si el servidor responde con error temporal (502, 503 o 504), reintenta automáticamente
    And retry until responseStatus != 502 && responseStatus != 503 && responseStatus != 504
    When method post
    Then status 200

    # 4. Obtenemos el valor real que devolvió la API según el campo indicado en el CSV
    * def obtenido = ''
    * if (campo == 'cuerpo') obtenido = response.trim()
    * if (campo != 'cuerpo') obtenido = response.errorMessage

    # 5. Preparamos el valor esperado
    #    Si en el CSV viene '<vacio>', lo convertimos a '""' (cadena vacía en texto)
    * def esperadoFinal = esperado
    * if (esperado == '<vacio>') esperadoFinal = '""'

    # 6. Validación final
    And match obtenido == esperadoFinal
    * print 'Resultado del caso [' + caso + ']:', response

    Examples:
      | read('classpath:data/signup-casos.csv') |