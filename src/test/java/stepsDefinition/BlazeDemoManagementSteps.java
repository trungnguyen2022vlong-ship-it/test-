package stepsDefinition;

import common.ContextSteps;
import common.CommonFunctions;
import io.cucumber.java.en.And;
import io.cucumber.java.en.Given;
import io.cucumber.java.en.Then;
import io.cucumber.java.en.When;
import org.junit.Assert;
import org.openqa.selenium.WebDriver;
import org.openqa.selenium.support.ui.WebDriverWait;
import pageObject.blazeDemoChoose;
import pageObject.blazeDemoConfirmation;
import pageObject.blazeDemoPurchase;
import pageObject.blazeDemoSelect;

import java.time.Duration;

public class BlazeDemoManagementSteps {
    WebDriver driver;
    WebDriverWait wait;
    CommonFunctions commonFunctions;
    blazeDemoSelect selectPage;
    blazeDemoChoose choosePage;
    blazeDemoPurchase purchasePage;
    blazeDemoConfirmation confirmationPage;

    public BlazeDemoManagementSteps() throws Throwable {
        ContextSteps contextSteps = new ContextSteps();
        if (System.getProperty("osName").trim().toLowerCase().contains("windows")
                || System.getProperty("osName").trim().toLowerCase().contains("mac")) {
            driver = contextSteps.getDriver();
            wait = new WebDriverWait(driver, Duration.ofSeconds(Integer.parseInt(System.getProperty("objectTimeout"))));
            commonFunctions = new CommonFunctions();
            selectPage = new blazeDemoSelect(driver);
            choosePage = new blazeDemoChoose(driver);
            purchasePage = new blazeDemoPurchase(driver);
            confirmationPage = new blazeDemoConfirmation(driver);
        }
    }

    @Given("I open web page the BlazeDemo")
    public void iOpenWebPageTheBlazeDemo() {
        try {
            System.out.println("Step: I open web page the BlazeDemo");
            commonFunctions.funcReadPropertiesFile("src/main/resources/data.properties");
            driver.get(System.getProperty("baseUrl"));
            boolean isDisplayed = selectPage.isHomePageDisplayed();
            Assert.assertTrue("BlazeDemo home page is not displayed!", isDisplayed);
        } catch (Exception e) {
            Assert.fail(e.getMessage());
        }
    }

    @When("I search flights from {string} to {string}")
    public void iSearchFlightsFromTo(String from, String to) {
        try {
            System.out.println("Step: I search flights from " + from + " to " + to);
            selectPage.funcFindFlight(from, to);
        } catch (Exception e) {
            Assert.fail(e.getMessage());
        }
    }

    @When("I search flights using configured route")
    public void iSearchFlightsUsingConfiguredRoute() {
        try {
            String from = System.getProperty("dFrom");
            String to = System.getProperty("dTo");
            System.out.println("Step: I search flights using configured route: " + from + " to " + to);
            selectPage.funcFindFlight(from, to);
        } catch (Exception e) {
            Assert.fail(e.getMessage());
        }
    }

    @Then("I verify the reserve page is displayed from {string} to {string}")
    public void iVerifyTheReservePageIsDisplayedFromTo(String from, String to) {
        System.out.println("Step: Verify reserve page is displayed from " + from + " to " + to);
        boolean isDisplayed = selectPage.isReservePageDisplayed(from, to);
        Assert.assertTrue("Reserve page is not displayed for route: " + from + " to " + to, isDisplayed);
    }

    @And("The flight list table should be visible")
    public void theFlightListTableShouldBeVisible() {
        System.out.println("Step: Verify flight list table is visible");
        boolean isVisible = selectPage.isFlightTableDisplayed();
        Assert.assertTrue("Flight list table is not visible!", isVisible);
    }

    @When("I choose flight number {int}")
    public void iChooseFlightNumber(int flightIndex) {
        try {
            System.out.println("Step: I choose flight number " + flightIndex);
            choosePage.funcClickButtonByIndex(flightIndex);
        } catch (Exception e) {
            Assert.fail(e.getMessage());
        }
    }

    @Then("I verify the purchase page is displayed")
    public void iVerifyThePurchasePageIsDisplayed() {
        System.out.println("Step: Verify purchase page is displayed");
        boolean isDisplayed = purchasePage.isPurchasePageDisplayed();
        Assert.assertTrue("Purchase page is not displayed!", isDisplayed);
    }

    @And("The purchase form should be visible")
    public void thePurchaseFormShouldBeVisible() {
        System.out.println("Step: Verify purchase form is visible");
        boolean isVisible = purchasePage.isPurchaseFormDisplayed();
        Assert.assertTrue("Purchase form is not visible!", isVisible);
    }

    @When("I fill purchase information: name {string}, address {string}, city {string}, state {string}, zip code {string}, card number {string}, card month {string}, card year {string}, name on card {string}")
    public void iFillPurchaseInformation(String name, String address, String city, String state, String zipCode,
                                         String cardNumber, String cardMonth, String cardYear, String nameOnCard) {
        try {
            System.out.println("Step: Fill purchase information for " + name);
            purchasePage.funcFillPurchaseInformation(name, address, city, state, zipCode, cardNumber, cardMonth, cardYear, nameOnCard);
        } catch (Exception e) {
            Assert.fail(e.getMessage());
        }
    }

    @When("I fill purchase information using configured data")
    public void iFillPurchaseInformationUsingConfiguredData() {
        try {
            System.out.println("Step: Fill purchase information using configured data");
            purchasePage.funcFillPurchaseInformationFromProperties();
        } catch (Exception e) {
            Assert.fail(e.getMessage());
        }
    }

    @When("I click on the Purchase Flight button")
    public void iClickOnThePurchaseFlightButton() {
        try {
            System.out.println("Step: I click on the Purchase Flight button");
            purchasePage.funcClickPurchaseFlight();
        } catch (Exception e) {
            Assert.fail(e.getMessage());
        }
    }

    @Then("I verify the confirmation page is displayed")
    public void iVerifyTheConfirmationPageIsDisplayed() {
        System.out.println("Step: Verify confirmation page is displayed");
        boolean isDisplayed = confirmationPage.isConfirmationPageDisplayed();
        Assert.assertTrue("Confirmation page is not displayed!", isDisplayed);
    }

    @And("The confirmation table should contain booking details")
    public void theConfirmationTableShouldContainBookingDetails() {
        System.out.println("Step: Verify confirmation table contains booking details");
        boolean hasDetails = confirmationPage.hasBookingDetails();
        Assert.assertTrue("Confirmation table does not contain valid booking details!", hasDetails);
    }
}
