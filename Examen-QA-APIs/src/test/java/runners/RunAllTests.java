package runners;

import com.intuit.karate.junit5.Karate;

class RunAllTests {

    @Karate.Test
    Karate testAll() {
        Karate karate = Karate.run("classpath:features");
        // Ejecucion secuencial para no saturar la API publica de demo
        karate.threads(1);
        String etiquetas = System.getProperty("karate.tags", "");
        if (!etiquetas.isBlank()) {
            karate = karate.tags(etiquetas);
        }
        return karate;
    }
}
