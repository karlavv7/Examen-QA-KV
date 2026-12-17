package com.kv.demoblaze.data;

import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import com.kv.demoblaze.models.Compra;

/**
 * Cada fila del CSV representa un caso de prueba y sus datos de compra.
 * Columnas = id,producto1,producto2,nombre,pais,ciudad,tarjeta,mes,anio
 */

public final class CompraDataReader {

    private static final String ARCHIVO_DATOS = "data/compras.csv";
    private static final Map<String, Compra> CASOS = cargarCasos();

    private CompraDataReader() {
    }

    /*
     * Obtiene los datos de un caso de compra a partir de su id
     * @param id del caso
     * @return datos de compra asociados al caso
     */
    public static Compra obtenerCaso(String id) {
        Compra compra = CASOS.get(id.trim());
        if (compra == null) {
            throw new IllegalArgumentException(
                "No existe el caso '" + id + "' en el archivo " + ARCHIVO_DATOS);
        }
        return compra;
    }

    private static Map<String, Compra> cargarCasos() {
        Map<String, Compra> casos = new LinkedHashMap<>();
        try (InputStream stream = CompraDataReader.class.getClassLoader()
            .getResourceAsStream(ARCHIVO_DATOS)) {
            if (stream == null) {
                throw new IllegalStateException(
                    "No se encontro el archivo de datos en el classpath: " + ARCHIVO_DATOS);
            }
            List<String> lineas = leerLineas(stream);
            if (lineas.size() < 2) {
                throw new IllegalStateException(
                    "El archivo de datos no contiene casos: " + ARCHIVO_DATOS);
            }
            Map<String, Integer> columnas = mapearColumnas(lineas.get(0));
            for (String linea : lineas.subList(1, lineas.size())) {
                Compra compra = construirCompra(linea.split(",", -1), columnas);
                casos.put(compra.getCaso(), compra);
            }
        } catch (IOException e) {
            throw new IllegalStateException("Error leyendo el archivo " + ARCHIVO_DATOS, e);
        }
        return casos;
    }

    private static List<String> leerLineas(InputStream stream) throws IOException {
        List<String> lineas = new ArrayList<>();
        try (BufferedReader reader = new BufferedReader(
            new InputStreamReader(stream, StandardCharsets.UTF_8))) {
            String linea;
            while ((linea = reader.readLine()) != null) {
                if (!linea.trim().isEmpty()) {
                    lineas.add(linea);
                }
            }
        }
        return lineas;
    }

    private static Map<String, Integer> mapearColumnas(String encabezado) {
        Map<String, Integer> columnas = new HashMap<>();
        String[] nombres = encabezado.replace("\uFEFF", "").split(",", -1);
        for (int i = 0; i < nombres.length; i++) {
            columnas.put(nombres[i].trim().toLowerCase(), i);
        }
        return columnas;
    }

    private static Compra construirCompra(String[] valores, Map<String, Integer> columnas) {
        return new Compra(
            valor(valores, columnas, "caso"),
            valor(valores, columnas, "producto1"),
            valor(valores, columnas, "producto2"),
            valor(valores, columnas, "nombre"),
            valor(valores, columnas, "pais"),
            valor(valores, columnas, "ciudad"),
            valor(valores, columnas, "tarjeta"),
            valor(valores, columnas, "mes"),
            valor(valores, columnas, "anio")
        );
    }

    private static String valor(String[] valores, Map<String, Integer> columnas, String columna) {
        Integer indice = columnas.get(columna);
        if (indice == null || indice >= valores.length) {
            throw new IllegalStateException("Falta la columna '" + columna + "' en el CSV");
        }
        return valores[indice].trim();
    }
}
