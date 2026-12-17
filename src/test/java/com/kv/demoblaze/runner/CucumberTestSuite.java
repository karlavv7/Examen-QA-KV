package com.kv.demoblaze.runner;

import org.junit.platform.suite.api.Suite;
import org.junit.platform.suite.api.IncludeEngines;
import org.junit.platform.suite.api.SelectClasspathResource;
import org.junit.platform.suite.api.ConfigurationParameter;

import static io.cucumber.junit.platform.engine.Constants.GLUE_PROPERTY_NAME;
import static io.cucumber.junit.platform.engine.Constants.PLUGIN_PROPERTY_NAME;

@Suite
@IncludeEngines("cucumber")
@SelectClasspathResource("features/compra.feature")
@ConfigurationParameter(key = GLUE_PROPERTY_NAME, value = "com.kv.demoblaze")
@ConfigurationParameter(
    key = PLUGIN_PROPERTY_NAME,
    value = "pretty, "
        + "html:target/cucumber-reports/cucumber.html, "
        + "json:target/cucumber-reports/cucumber.json, "
        + "net.serenitybdd.cucumber.core.plugin.SerenityReporterParallel"
)
public class CucumberTestSuite {
}
