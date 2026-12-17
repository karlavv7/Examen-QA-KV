package com.kv.demoblaze.questions;

import net.serenitybdd.screenplay.Actor;
import net.serenitybdd.screenplay.Question;
import net.serenitybdd.screenplay.targets.Target;

import java.util.List;
import java.util.stream.Collectors;

import static com.kv.demoblaze.userinterfaces.Carrito.FILAS_PRODUCTOS;

/**
 * Devuelve el texto de cada fila de producto del carrito.
 */

public class ProductosEnCarrito implements Question<List<String>> {

    public static ProductosEnCarrito enLaPagina() {
        return new ProductosEnCarrito();
    }

    @Override
    public List<String> answeredBy(Actor actor) {
        return textos(FILAS_PRODUCTOS, actor);
    }

    private List<String> textos(Target target, Actor actor) {
        return target.resolveAllFor(actor).stream()
            .map(elemento -> elemento.getText().trim())
            .collect(Collectors.toList());
    }
}
