package com.kv.demoblaze.stepdefinitions;

import io.cucumber.java.After;
import io.cucumber.java.Before;
import io.cucumber.java.en.Given;
import io.cucumber.java.en.Then;
import io.cucumber.java.en.When;
import net.serenitybdd.screenplay.Actor;
import net.serenitybdd.screenplay.actions.Open;
import net.serenitybdd.screenplay.actors.OnStage;
import net.serenitybdd.screenplay.actors.OnlineCast;
import com.kv.demoblaze.data.CompraDataReader;
import com.kv.demoblaze.models.Compra;
import com.kv.demoblaze.questions.CantidadDeProductosCarrito;
import com.kv.demoblaze.questions.DetalleDeCompra;
import com.kv.demoblaze.questions.MensajeDeConfirmacion;
import com.kv.demoblaze.questions.ProductosEnCarrito;
import com.kv.demoblaze.tasks.AgregarProducto;
import com.kv.demoblaze.tasks.CompletarFormulario;
import com.kv.demoblaze.tasks.FinalizarCompra;
import com.kv.demoblaze.tasks.VisualizarCarrito;

import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;

public class CompraStepDefinitions {

    private static final String URL_TIENDA = "https://www.demoblaze.com/";
    private static final String CLAVE_COMPRA = "compra";

    @Before
    public void prepararEscenario() {
        OnStage.setTheStage(new OnlineCast());
    }

    @After
    public void cerrarEscenario() {
        OnStage.drawTheCurtain();
    }

    @Given("que el usuario ingresa a Demoblaze")
    public void ingresarADemoblaze() {
        OnStage.theActorCalled("Usuario").wasAbleTo(Open.url(URL_TIENDA));
    }

    @When("agrega dos productos del caso {string} al carrito")
    public void agregarLosDosProductos(String caso) {
        Compra compra = CompraDataReader.obtenerCaso(caso);
        Actor usuario = OnStage.theActorInTheSpotlight();
        usuario.remember(CLAVE_COMPRA, compra);
        usuario.attemptsTo(
            AgregarProducto.alCarrito(compra.getProducto1()),
            AgregarProducto.alCarrito(compra.getProducto2())
        );
    }

    @When("visualiza el carrito")
    public void visualizarElCarrito() {
        Actor usuario = OnStage.theActorInTheSpotlight();
        Compra compra = usuario.recall(CLAVE_COMPRA);

        usuario.attemptsTo(VisualizarCarrito.deLaTienda(
            compra.getProducto1(), compra.getProducto2()));

        List<String> productos = usuario.asksFor(ProductosEnCarrito.enLaPagina());

        assertThat(usuario.asksFor(CantidadDeProductosCarrito.enLaPagina()))
            .as("Cantidad de productos en el carrito")
            .isGreaterThanOrEqualTo(2);
        assertThat(String.join(" | ", productos))
            .as("Productos listados en el carrito")
            .containsIgnoringCase(compra.getProducto1())
            .containsIgnoringCase(compra.getProducto2());
    }

    @When("completa el formulario de compra con los datos del caso {string}")
    public void completarFormularioDeCompra(String caso) {
        Compra compra = CompraDataReader.obtenerCaso(caso);
        Actor usuario = OnStage.theActorInTheSpotlight();
        usuario.remember(CLAVE_COMPRA, compra);
        usuario.attemptsTo(CompletarFormulario.conLosDatos(compra));
    }

    @When("finaliza la compra")
    public void finalizarLaCompra() {
        OnStage.theActorInTheSpotlight().attemptsTo(FinalizarCompra.enLaTienda());
    }

    @Then("deberia visualizar la confirmación de la compra")
    public void validarConfirmacionDeCompra() {
        Actor usuario = OnStage.theActorInTheSpotlight();
        Compra compra = usuario.recall(CLAVE_COMPRA);

        String mensaje = usuario.asksFor(MensajeDeConfirmacion.enLaPagina());
        String detalle = usuario.asksFor(DetalleDeCompra.enLaPagina());

        assertThat(mensaje)
            .as("Mensaje de confirmación de la compra")
            .containsIgnoringCase("Thank you for your purchase");
        assertThat(detalle)
            .as("Detalle de la compra")
            .containsIgnoringCase(compra.getNombre())
            .containsIgnoringCase(compra.getTarjeta());
    }
}
