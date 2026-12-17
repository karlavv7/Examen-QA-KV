package com.kv.demoblaze.models;

/**
 * Modelo que representa un caso de compra
 */
public class Compra {

    private final String caso;
    private final String producto1;
    private final String producto2;
    private final String nombre;
    private final String pais;
    private final String ciudad;
    private final String tarjeta;
    private final String mes;
    private final String anio;

    public Compra(String caso, String producto1, String producto2, String nombre,
                  String pais, String ciudad, String tarjeta, String mes, String anio) {
        this.caso = caso;
        this.producto1 = producto1;
        this.producto2 = producto2;
        this.nombre = nombre;
        this.pais = pais;
        this.ciudad = ciudad;
        this.tarjeta = tarjeta;
        this.mes = mes;
        this.anio = anio;
    }

    public String getCaso() {
        return caso;
    }

    public String getProducto1() {
        return producto1;
    }

    public String getProducto2() {
        return producto2;
    }

    public String getNombre() {
        return nombre;
    }

    public String getPais() {
        return pais;
    }

    public String getCiudad() {
        return ciudad;
    }

    public String getTarjeta() {
        return tarjeta;
    }

    public String getMes() {
        return mes;
    }

    public String getAnio() {
        return anio;
    }

    @Override
    public String toString() {
        return "Compra{"
            + "caso='" + caso + '\''
            + ", producto1='" + producto1 + '\''
            + ", producto2='" + producto2 + '\''
            + ", nombre='" + nombre + '\''
            + ", pais='" + pais + '\''
            + ", ciudad='" + ciudad + '\''
            + ", tarjeta='" + tarjeta + '\''
            + ", mes='" + mes + '\''
            + ", anio='" + anio + '\''
            + '}';
    }
}
