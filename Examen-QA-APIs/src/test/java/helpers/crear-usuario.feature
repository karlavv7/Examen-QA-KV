@ignore
Feature: Ayudante reutilizable - registra un usuario en DemoBlaze

  Scenario: Registrar usuario
    # 1. Recibimos baseUrl, usuario y clave desde el archivo que llama a este ayudante
    * url baseUrl

    # 2. Armamos el cuerpo JSON con los datos recibidos
    * def cuerpoPeticion = { username: '#(usuario)', password: '#(clave)' }

    # 3. Enviamos la petición de registro al endpoint /signup
    Given path 'signup'
    And request cuerpoPeticion
    # Si la API responde con un error temporal (502, 503 o 504), Karate vuelve a intentar
    And retry until responseStatus != 502 && responseStatus != 503 && responseStatus != 504
    When method post
    Then status 200