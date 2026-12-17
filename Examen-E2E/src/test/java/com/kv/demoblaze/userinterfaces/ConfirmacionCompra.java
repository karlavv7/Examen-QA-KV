package com.kv.demoblaze.userinterfaces;

import net.serenitybdd.screenplay.targets.Target;

/**
 * Elementos del modal de confirmacion al finalizar una compra
 */

public class ConfirmacionCompra {

    public static final Target MENSAJE = Target
        .the("mensaje de confirmacion de la compra")
        .locatedBy(".sweet-alert h2");

    public static final Target DETALLE = Target
        .the("detalle de la compra")
        .locatedBy(".sweet-alert p");

    public static final Target BOTON_OK = Target
        .the("boton 'OK' de la confirmacion")
        .locatedBy(".sweet-alert .confirm");
}
