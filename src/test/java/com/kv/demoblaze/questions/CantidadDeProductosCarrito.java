package com.kv.demoblaze.questions;

import net.serenitybdd.screenplay.Actor;
import net.serenitybdd.screenplay.Question;

import static com.kv.demoblaze.userinterfaces.Carrito.FILAS_PRODUCTOS;

/**
 * Cuenta los productos que se muestran en la pagina del carrito.
 */

public class CantidadDeProductosCarrito implements Question<Integer> {

    public static CantidadDeProductosCarrito enLaPagina() {
        return new CantidadDeProductosCarrito();
    }

    @Override
    public Integer answeredBy(Actor actor) {
        return FILAS_PRODUCTOS.resolveAllFor(actor).size();
    }
}
