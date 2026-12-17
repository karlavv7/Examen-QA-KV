package runners;

import com.intuit.karate.junit5.Karate;

/**
 * Ejecuta todas las pruebas Karate (.feature) de src/test/java/features.
 *
 *   gradlew test                        -> todos los escenarios
 *   gradlew test -Dkarate.tags=@signup  -> solo los escenarios de signup
 *   gradlew test -Dkarate.tags=@login   -> solo los escenarios de login
 *   gradlew test -Dkarate.tags=@outline -> solo los Scenario Outline (CSV)
 */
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
