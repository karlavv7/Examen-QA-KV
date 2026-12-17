package com.kv.demoblaze.tasks;

import net.serenitybdd.screenplay.Actor;
import net.serenitybdd.screenplay.Task;
import net.serenitybdd.screenplay.Tasks;
import net.serenitybdd.screenplay.actions.Open;
import net.serenitybdd.screenplay.waits.WaitUntil;

import static net.serenitybdd.screenplay.matchers.WebElementStateMatchers.isVisible;
import static com.kv.demoblaze.userinterfaces.Carrito.PRODUCTO_EN_CARRITO;

/**
 * Abre el carrito y espera a que se listen los dos productos del caso.
 */

public class VisualizarCarrito implements Task {

    private static final String URL_CARRITO = "https://www.demoblaze.com/cart.html";

    private final String producto1;
    private final String producto2;

    public VisualizarCarrito(String producto1, String producto2) {
        this.producto1 = producto1;
        this.producto2 = producto2;
    }

    public static VisualizarCarrito deLaTienda(String producto1, String producto2) {
        return Tasks.instrumented(VisualizarCarrito.class, producto1, producto2);
    }

    @Override
    public <T extends Actor> void performAs(T actor) {
        actor.attemptsTo(
            Open.url(URL_CARRITO),
            WaitUntil.the(PRODUCTO_EN_CARRITO.of(producto1), isVisible())
                .forNoMoreThan(15).seconds(),
            WaitUntil.the(PRODUCTO_EN_CARRITO.of(producto2), isVisible())
                .forNoMoreThan(15).seconds()
        );
    }

    @Override
    public String toString() {
        return "visualiza el carrito de compras con los productos '" + producto1
            + "' y '" + producto2 + "'";
    }
}
