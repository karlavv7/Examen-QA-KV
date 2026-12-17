package com.kv.demoblaze.questions;

import net.serenitybdd.screenplay.Actor;
import net.serenitybdd.screenplay.Question;
import net.serenitybdd.screenplay.targets.Target;

import static com.kv.demoblaze.userinterfaces.ConfirmacionCompra.MENSAJE;

/**
 * Devuelve el mensaje mostrado por el modal de confirmacion de compra.
 */

public class MensajeDeConfirmacion implements Question<String> {

    public static MensajeDeConfirmacion enLaPagina() {
        return new MensajeDeConfirmacion();
    }

    @Override
    public String answeredBy(Actor actor) {
        return texto(MENSAJE, actor);
    }

    private String texto(Target target, Actor actor) {
        return target.resolveFor(actor).getText().trim();
    }
}
