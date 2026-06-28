package pageObject;

import common.CommonFunctions;
import org.junit.Assert;
import org.openqa.selenium.By;
import org.openqa.selenium.WebDriver;
import org.openqa.selenium.support.ui.ExpectedConditions;
import org.openqa.selenium.support.ui.WebDriverWait;

import java.time.Duration;

public class blazeDemoConfirmation {
    WebDriver driver;
    CommonFunctions commonFunction = new CommonFunctions();
    int intTimeOut = Integer.parseInt(System.getProperty("objectTimeout").trim());

    By titleConfirmation = By.xpath("//h1[contains(text(),'Thank you for your purchase today')]");
    By tableConfirmation = By.xpath("//table");
    By rowId = By.xpath("//td[text()='Id']/following-sibling::td");
    By rowStatus = By.xpath("//td[text()='Status']/following-sibling::td");
    By rowAmount = By.xpath("//td[text()='Amount']/following-sibling::td");
    By rowCardNumber = By.xpath("//td[text()='Card Number']/following-sibling::td");
    By rowExpiration = By.xpath("//td[text()='Expiration']/following-sibling::td");

    public blazeDemoConfirmation(WebDriver driver) {
        this.driver = driver;
    }

    public boolean isConfirmationPageDisplayed() {
        try {
            WebDriverWait wait = new WebDriverWait(driver, Duration.ofSeconds(intTimeOut));
            wait.until(ExpectedConditions.titleContains("BlazeDemo Confirmation"));
            commonFunction.waitUntilElementLocated(driver, titleConfirmation, intTimeOut);
            return driver.findElement(titleConfirmation).isDisplayed();
        } catch (Exception e) {
            Assert.fail("Confirmation page is not displayed: " + e.getMessage());
        }
        return false;
    }

    public boolean hasBookingDetails() {
        try {
            commonFunction.waitUntilElementLocated(driver, tableConfirmation, intTimeOut);
            String id = driver.findElement(rowId).getText().trim();
            String status = driver.findElement(rowStatus).getText().trim();
            String amount = driver.findElement(rowAmount).getText().trim();
            String cardNumber = driver.findElement(rowCardNumber).getText().trim();
            String expiration = driver.findElement(rowExpiration).getText().trim();

            System.out.println("Booking id: " + id);
            System.out.println("Booking status: " + status);
            System.out.println("Booking amount: " + amount);
            System.out.println("Booking card number: " + cardNumber);
            System.out.println("Booking expiration: " + expiration);

            return !id.isEmpty()
                    && status.equalsIgnoreCase("PendingCapture")
                    && amount.contains("USD")
                    && !cardNumber.isEmpty()
                    && !expiration.isEmpty();
        } catch (Exception e) {
            Assert.fail("Confirmation table does not contain booking details: " + e.getMessage());
        }
        return false;
    }
}
