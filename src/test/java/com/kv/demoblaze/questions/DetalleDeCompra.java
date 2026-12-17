package com.kv.demoblaze.questions;

import net.serenitybdd.screenplay.Actor;
import net.serenitybdd.screenplay.Question;

import static com.kv.demoblaze.userinterfaces.ConfirmacionCompra.DETALLE;

public class DetalleDeCompra implements Question<String> {

    public static DetalleDeCompra enLaPagina() {
        return new DetalleDeCompra();
    }

    @Override
    public String answeredBy(Actor actor) {
        return DETALLE.resolveFor(actor).getText().trim();
    }
}
