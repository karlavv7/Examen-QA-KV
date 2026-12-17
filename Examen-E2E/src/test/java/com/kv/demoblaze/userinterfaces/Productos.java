package com.kv.demoblaze.userinterfaces;

import net.serenitybdd.screenplay.targets.Target;

/**
 * Elementos del catalogo y de la pagina de detalle de producto
 */

public class Productos {

    public static final Target TITULO_PRODUCTO = Target
        .the("titulo del producto {0}")
        .locatedBy("//div[@id='tbodyid']//h4/a[normalize-space(text())='{0}']");

    public static final Target BOTON_AGREGAR_DETALLE = Target
        .the("boton 'Add to cart' de la pagina de detalle")
        .locatedBy("//a[contains(@class,'btn-success')][normalize-space(.)='Add to cart']");

    public static final Target ENLACE_INICIO = Target
        .the("enlace 'PRODUCT STORE' de la barra de navegacion")
        .locatedBy("//a[contains(@class,'navbar-brand')]");
}
