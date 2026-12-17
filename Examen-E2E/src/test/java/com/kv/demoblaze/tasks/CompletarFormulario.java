package com.kv.demoblaze.tasks;

import net.serenitybdd.screenplay.Actor;
import net.serenitybdd.screenplay.Task;
import net.serenitybdd.screenplay.Tasks;
import net.serenitybdd.screenplay.actions.Click;
import net.serenitybdd.screenplay.actions.Enter;
import net.serenitybdd.screenplay.waits.WaitUntil;
import com.kv.demoblaze.models.Compra;

import static net.serenitybdd.screenplay.matchers.WebElementStateMatchers.isVisible;
import static com.kv.demoblaze.userinterfaces.Carrito.BOTON_PLACE_ORDER;
import static com.kv.demoblaze.userinterfaces.FormularioCompra.ANIO;
import static com.kv.demoblaze.userinterfaces.FormularioCompra.CIUDAD;
import static com.kv.demoblaze.userinterfaces.FormularioCompra.MES;
import static com.kv.demoblaze.userinterfaces.FormularioCompra.NOMBRE;
import static com.kv.demoblaze.userinterfaces.FormularioCompra.PAIS;
import static com.kv.demoblaze.userinterfaces.FormularioCompra.TARJETA;


public class CompletarFormulario implements Task {

    private final Compra compra;

    public CompletarFormulario(Compra compra) {
        this.compra = compra;
    }

    public static CompletarFormulario conLosDatos(Compra compra) {
        return Tasks.instrumented(CompletarFormulario.class, compra);
    }

    @Override
    public <T extends Actor> void performAs(T actor) {
        actor.attemptsTo(
            Click.on(BOTON_PLACE_ORDER),
            WaitUntil.the(NOMBRE, isVisible()).forNoMoreThan(10).seconds(),
            Enter.theValue(compra.getNombre()).into(NOMBRE),
            Enter.theValue(compra.getPais()).into(PAIS),
            Enter.theValue(compra.getCiudad()).into(CIUDAD),
            Enter.theValue(compra.getTarjeta()).into(TARJETA),
            Enter.theValue(compra.getMes()).into(MES),
            Enter.theValue(compra.getAnio()).into(ANIO)
        );
    }

    @Override
    public String toString() {
        return "completa el formulario de compra del caso " + compra.getCaso();
    }
}
