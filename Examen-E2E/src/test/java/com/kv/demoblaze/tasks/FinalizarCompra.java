package com.kv.demoblaze.tasks;

import net.serenitybdd.screenplay.Actor;
import net.serenitybdd.screenplay.Task;
import net.serenitybdd.screenplay.Tasks;
import net.serenitybdd.screenplay.actions.Click;
import net.serenitybdd.screenplay.waits.WaitUntil;

import static net.serenitybdd.screenplay.matchers.WebElementStateMatchers.isVisible;
import static com.kv.demoblaze.userinterfaces.ConfirmacionCompra.MENSAJE;
import static com.kv.demoblaze.userinterfaces.FormularioCompra.BOTON_COMPRAR;

/**
 * Confirma la compra en el formulario y espera el mensaje de confirmacion.
 */

public class FinalizarCompra implements Task {

    public static FinalizarCompra enLaTienda() {
        return Tasks.instrumented(FinalizarCompra.class);
    }

    @Override
    public <T extends Actor> void performAs(T actor) {
        actor.attemptsTo(
            Click.on(BOTON_COMPRAR),
            WaitUntil.the(MENSAJE, isVisible()).forNoMoreThan(15).seconds()
        );
    }

    @Override
    public String toString() {
        return "finaliza la compra";
    }
}
