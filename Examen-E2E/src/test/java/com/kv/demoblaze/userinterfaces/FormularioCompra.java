package com.kv.demoblaze.userinterfaces;

import net.serenitybdd.screenplay.targets.Target;

/**
 * Campos del formulario 
 */

public class FormularioCompra {

    public static final Target NOMBRE = Target
        .the("campo Name")
        .locatedBy("#name");

    public static final Target PAIS = Target
        .the("campo Country")
        .locatedBy("#country");

    public static final Target CIUDAD = Target
        .the("campo City")
        .locatedBy("#city");

    public static final Target TARJETA = Target
        .the("campo Credit card")
        .locatedBy("#card");

    public static final Target MES = Target
        .the("campo Month")
        .locatedBy("#month");

    public static final Target ANIO = Target
        .the("campo Year")
        .locatedBy("#year");

    public static final Target BOTON_COMPRAR = Target
        .the("boton Purchase")
        .locatedBy("//div[@id='orderModal']//button[@onclick='purchaseOrder()']");
}
