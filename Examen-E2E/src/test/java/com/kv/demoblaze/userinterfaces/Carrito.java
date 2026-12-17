package com.kv.demoblaze.userinterfaces;

import net.serenitybdd.screenplay.targets.Target;

/**
 * Elementos de la barra de navegacion y de la pagina del carrito
 */

public class Carrito {

    public static final Target ENLACE_CARRITO = Target
        .the("enlace 'Cart' de la barra de navegacion")
        .locatedBy("#cartur");

    public static final Target FILAS_PRODUCTOS = Target
        .the("filas de productos del carrito")
        .locatedBy("#tbodyid tr");

    public static final Target PRODUCTO_EN_CARRITO = Target
        .the("producto '{0}' listado en el carrito")
        .locatedBy("//*[@id='tbodyid']//tr[.//td[normalize-space(.)='{0}']]");

    public static final Target BOTON_PLACE_ORDER = Target
        .the("boton 'Place Order'")
        .locatedBy("//button[normalize-space(.)='Place Order']");
}
