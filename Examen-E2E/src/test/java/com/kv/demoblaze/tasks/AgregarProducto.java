package com.kv.demoblaze.tasks;

import net.serenitybdd.screenplay.Actor;
import net.serenitybdd.screenplay.Task;
import net.serenitybdd.screenplay.Tasks;
import net.serenitybdd.screenplay.actions.Click;
import net.serenitybdd.screenplay.waits.WaitUntil;
import com.kv.demoblaze.interactions.AceptarAlerta;

import static net.serenitybdd.screenplay.matchers.WebElementStateMatchers.isVisible;
import static com.kv.demoblaze.userinterfaces.Productos.BOTON_AGREGAR_DETALLE;
import static com.kv.demoblaze.userinterfaces.Productos.ENLACE_INICIO;
import static com.kv.demoblaze.userinterfaces.Productos.TITULO_PRODUCTO;

public class AgregarProducto implements Task {

    private final String nombreProducto;

    public AgregarProducto(String nombreProducto) {
        this.nombreProducto = nombreProducto;
    }

    public static AgregarProducto alCarrito(String nombreProducto) {
        return Tasks.instrumented(AgregarProducto.class, nombreProducto);
    }

    @Override
    public <T extends Actor> void performAs(T actor) {
        actor.attemptsTo(
            WaitUntil.the(TITULO_PRODUCTO.of(nombreProducto), isVisible())
                .forNoMoreThan(20).seconds(),
            Click.on(TITULO_PRODUCTO.of(nombreProducto)),
            WaitUntil.the(BOTON_AGREGAR_DETALLE, isVisible())
                .forNoMoreThan(20).seconds(),
            Click.on(BOTON_AGREGAR_DETALLE),
            AceptarAlerta.deLaTienda(),
            Click.on(ENLACE_INICIO)
        );
    }

    @Override
    public String toString() {
        return "agrega el producto '" + nombreProducto + "' al carrito";
    }
}
