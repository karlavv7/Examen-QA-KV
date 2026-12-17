Feature: Compra de dos productos en Demoblaze

  Como cliente de la tienda Demoblaze
  Quiero agregar dos productos al carrito y finalizar la compra
  Para validar el flujo de compra

  Background:
    Given que el usuario ingresa a Demoblaze

  @compra @e2e
  Scenario Outline: Compra exitosa de dos productos con los datos del caso <caso>
    When agrega dos productos del caso "<caso>" al carrito
    And visualiza el carrito
    And completa el formulario de compra con los datos del caso "<caso>"
    And finaliza la compra
    Then deberia visualizar la confirmación de la compra

    Examples:
      | caso  |
      | CP-01 |
      | CP-02 |
