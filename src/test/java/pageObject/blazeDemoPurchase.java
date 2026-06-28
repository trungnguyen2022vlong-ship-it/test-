package pageObject;

import common.CommonFunctions;
import io.appium.java_client.AppiumDriver;
import org.junit.Assert;
import org.openqa.selenium.By;
import org.openqa.selenium.JavascriptExecutor;
import org.openqa.selenium.WebDriver;
import org.openqa.selenium.WebElement;
import org.openqa.selenium.support.ui.ExpectedConditions;
import org.openqa.selenium.support.ui.WebDriverWait;

import java.time.Duration;

public class blazeDemoPurchase {
	WebDriver driver;
	AppiumDriver appiumDriver;
	CommonFunctions commonFunction = new CommonFunctions();
	int intTimeOut = Integer.parseInt(System.getProperty("objectTimeout").trim());

	By titlePurchase = By.xpath("//h2[contains(text(),'Your flight') and contains(text(),'has been reserved')]");
	By blazeName = By.name("inputName");
	By blazeAddress = By.name("address");
	By blazeCity = By.name("city");
	By blazeState = By.name("state");
	By blazeZipCode = By.name("zipCode");
	By blazeCreditCardNumber = By.name("creditCardNumber");
	By blazeCreditCardMonth = By.xpath("//input[@name='creditCardMonth']");
	By blazeCreditCardYear = By.xpath("//input[@name='creditCardYear']");
	By blazeCreditCardName = By.name("nameOnCard");

	By btnPurchaseFlight = By.xpath("//input[@name='rememberMe']/parent::label/../input");

	public blazeDemoPurchase(WebDriver driver) {
		if (System.getProperty("osName").trim().toLowerCase().contains("android")) {
			this.appiumDriver = (AppiumDriver) driver;
		} else {
			this.driver = driver;
		}
	}

	public void funcEnterInformation() {
		try {
			if (System.getProperty("osName").trim().toLowerCase().contains("windows")
					|| System.getProperty("osName").trim().toLowerCase().contains("mac")) {

				funcFillPurchaseInformation(
						System.getProperty("dBlazeName").trim(),
						System.getProperty("dBlazeAddress").trim(),
						System.getProperty("dBlazeCity").trim(),
						System.getProperty("dBlazeState").trim(),
						System.getProperty("dBlazeZipCode").trim(),
						System.getProperty("dBlazeCreditCardNumber").trim(),
						System.getProperty("dBlazeCreditCardMonth").trim(),
						System.getProperty("dBlazeCreditCardYear").trim(),
						System.getProperty("dBlazeCreditCardName").trim()
				);
				funcClickPurchaseFlight();
			}

			if (System.getProperty("osName").trim().toLowerCase().contains("android")
					|| System.getProperty("osName").trim().toLowerCase().contains("ios")) {

				appiumDriver.findElement(blazeName).sendKeys(System.getProperty("dBlazeName").trim());
				appiumDriver.findElement(blazeAddress).sendKeys(System.getProperty("dBlazeAddress").trim());
				appiumDriver.findElement(blazeCity).sendKeys(System.getProperty("dBlazeCity").trim());
				appiumDriver.findElement(blazeState).sendKeys(System.getProperty("dBlazeState").trim());
				appiumDriver.findElement(blazeZipCode).sendKeys(System.getProperty("dBlazeZipCode").trim());
				appiumDriver.findElement(blazeCreditCardNumber)
						.sendKeys(System.getProperty("dBlazeCreditCardNumber").trim());
				appiumDriver.findElement(blazeCreditCardMonth).clear();
				appiumDriver.findElement(blazeCreditCardMonth)
						.sendKeys(System.getProperty("dBlazeCreditCardMonth").trim());
				appiumDriver.findElement(blazeCreditCardYear).clear();
				appiumDriver.findElement(blazeCreditCardYear)
						.sendKeys(System.getProperty("dBlazeCreditCardYear").trim());
				appiumDriver.findElement(blazeCreditCardName)
						.sendKeys(System.getProperty("dBlazeCreditCardName").trim());

				WebElement button = appiumDriver.findElement(btnPurchaseFlight);
				((JavascriptExecutor) appiumDriver).executeScript("arguments[0].click();", button);
			}
		} catch (Exception e) {
			Assert.fail(e.getMessage());
		}
	}

	public boolean isPurchasePageDisplayed() {
		try {
			if (isDesktop()) {
				WebDriverWait wait = new WebDriverWait(driver, Duration.ofSeconds(intTimeOut));
				wait.until(ExpectedConditions.titleContains("BlazeDemo Purchase"));
				commonFunction.waitUntilElementLocated(driver, titlePurchase, intTimeOut);
				return driver.findElement(titlePurchase).isDisplayed();
			}
		} catch (Exception e) {
			Assert.fail("Purchase page is not displayed: " + e.getMessage());
		}
		return false;
	}

	public boolean isPurchaseFormDisplayed() {
		try {
			if (isDesktop()) {
				commonFunction.waitUntilElementLocated(driver, blazeName, intTimeOut);
				return driver.findElement(blazeName).isDisplayed()
						&& driver.findElement(blazeAddress).isDisplayed()
						&& driver.findElement(blazeCreditCardNumber).isDisplayed()
						&& driver.findElement(btnPurchaseFlight).isDisplayed();
			}
		} catch (Exception e) {
			Assert.fail("Purchase form is not displayed: " + e.getMessage());
		}
		return false;
	}

	public void funcFillPurchaseInformation(String name, String address, String city, String state, String zipCode,
											String cardNumber, String cardMonth, String cardYear, String nameOnCard) {
		try {
			if (isDesktop()) {
				commonFunction.waitUntilElementLocated(driver, blazeName, intTimeOut);
				driver.findElement(blazeName).clear();
				driver.findElement(blazeName).sendKeys(name);
				driver.findElement(blazeAddress).clear();
				driver.findElement(blazeAddress).sendKeys(address);
				driver.findElement(blazeCity).clear();
				driver.findElement(blazeCity).sendKeys(city);
				driver.findElement(blazeState).clear();
				driver.findElement(blazeState).sendKeys(state);
				driver.findElement(blazeZipCode).clear();
				driver.findElement(blazeZipCode).sendKeys(zipCode);
				driver.findElement(blazeCreditCardNumber).clear();
				driver.findElement(blazeCreditCardNumber).sendKeys(cardNumber);
				driver.findElement(blazeCreditCardMonth).clear();
				driver.findElement(blazeCreditCardMonth).sendKeys(cardMonth);
				driver.findElement(blazeCreditCardYear).clear();
				driver.findElement(blazeCreditCardYear).sendKeys(cardYear);
				driver.findElement(blazeCreditCardName).clear();
				driver.findElement(blazeCreditCardName).sendKeys(nameOnCard);
			}
		} catch (Exception e) {
			Assert.fail("Failed to fill purchase information: " + e.getMessage());
		}
	}

	public void funcFillPurchaseInformationFromProperties() {
		funcFillPurchaseInformation(
				System.getProperty("dBlazeName").trim(),
				System.getProperty("dBlazeAddress").trim(),
				System.getProperty("dBlazeCity").trim(),
				System.getProperty("dBlazeState").trim(),
				System.getProperty("dBlazeZipCode").trim(),
				System.getProperty("dBlazeCreditCardNumber").trim(),
				System.getProperty("dBlazeCreditCardMonth").trim(),
				System.getProperty("dBlazeCreditCardYear").trim(),
				System.getProperty("dBlazeCreditCardName").trim()
		);
	}

	public void funcClickPurchaseFlight() {
		try {
			if (isDesktop()) {
				commonFunction.waitUntilElementLocated(driver, btnPurchaseFlight, intTimeOut);
				driver.findElement(btnPurchaseFlight).click();
			}
		} catch (Exception e) {
			Assert.fail("Failed to click Purchase Flight button: " + e.getMessage());
		}
	}

	private boolean isDesktop() {
		return System.getProperty("osName").trim().toLowerCase().contains("windows")
				|| System.getProperty("osName").trim().toLowerCase().contains("mac");
	}

}
