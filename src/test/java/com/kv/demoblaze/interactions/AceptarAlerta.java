package com.kv.demoblaze.interactions;

import net.serenitybdd.screenplay.Actor;
import net.serenitybdd.screenplay.Interaction;
import net.serenitybdd.screenplay.abilities.BrowseTheWeb;
import org.openqa.selenium.NoAlertPresentException;
import org.openqa.selenium.WebDriver;
import org.openqa.selenium.support.ui.ExpectedConditions;
import org.openqa.selenium.support.ui.WebDriverWait;

import java.time.Duration;


public class AceptarAlerta implements Interaction {

    private static final Duration ESPERA = Duration.ofSeconds(10);

    public static AceptarAlerta deLaTienda() {
        return new AceptarAlerta();
    }

    @Override
    public <T extends Actor> void performAs(T actor) {
        WebDriver driver = BrowseTheWeb.as(actor).getDriver();
        new WebDriverWait(driver, ESPERA)
            .ignoring(NoAlertPresentException.class)
            .until(ExpectedConditions.alertIsPresent());
        driver.switchTo().alert().accept();
    }
}
