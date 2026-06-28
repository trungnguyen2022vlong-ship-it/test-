package pageObject;

import common.CommonFunctions;
import io.appium.java_client.AppiumDriver;
import org.junit.Assert;
import org.openqa.selenium.By;
import org.openqa.selenium.WebDriver;
import org.openqa.selenium.WebElement;
import org.openqa.selenium.support.ui.ExpectedConditions;
import org.openqa.selenium.support.ui.Select;
import org.openqa.selenium.support.ui.WebDriverWait;

import java.time.Duration;
import java.util.List;

public class blazeDemoSelect {
	WebDriver driver;
	AppiumDriver appiumDriver;

	By titleHome = By.xpath("//h1[contains(text(),'Welcome to the Simple Travel Agency')]");
	By cboFrom = By.name("fromPort");
	By cboTo = By.name("toPort");

	By btnFindFlight = By.xpath("//input[@value='Find Flights']");
	By titleReserve = By.xpath("//h3[contains(text(),'Flights from')]");
	By tableFlights = By.xpath("//table");
	By listFlightRows = By.xpath("//table//tbody//tr");

	CommonFunctions commonFunction = new CommonFunctions();

	int intTimeOut = Integer.parseInt(System.getProperty("objectTimeout").trim());

	public blazeDemoSelect(WebDriver driver) {
		if (System.getProperty("osName").trim().toLowerCase().contains("android")) {
			this.appiumDriver = (AppiumDriver) driver;
		} else {
			this.driver = driver;
		}
	}

	public void funcFindFlight(String strFrom, String strTo) {
		try {
			if (System.getProperty("osName").trim().toLowerCase().contains("windows")
					|| System.getProperty("osName").trim().toLowerCase().contains("mac")) {
				commonFunction.waitUntilElementLocated(driver, btnFindFlight, intTimeOut);

				driver.findElement(cboFrom).click();
				new Select(driver.findElement(cboFrom)).selectByVisibleText(strFrom);

				driver.findElement(cboTo).click();
				new Select(driver.findElement(cboTo)).selectByVisibleText(strTo);

				driver.findElement(btnFindFlight).click();
				Thread.sleep(Integer.parseInt(System.getProperty("timeSleep").trim()));
			}

			if (System.getProperty("osName").trim().toLowerCase().contains("android")
					|| System.getProperty("osName").trim().toLowerCase().contains("ios")) {

				commonFunction.waitUntilElementLocated(appiumDriver, cboFrom, intTimeOut);

				appiumDriver.findElement(cboFrom).click();
				new Select(appiumDriver.findElement(cboFrom)).selectByVisibleText(strFrom);

				commonFunction.waitUntilElementLocated(appiumDriver, cboFrom, intTimeOut);

				appiumDriver.findElement(cboTo).click();
				new Select(appiumDriver.findElement(cboTo)).selectByVisibleText(strTo);

				commonFunction.waitUntilElementLocated(appiumDriver, cboFrom, intTimeOut);

				appiumDriver.findElement(btnFindFlight).click();
				java.lang.Thread.sleep(Integer.parseInt(System.getProperty("timeSleep").trim()));
			}
		} catch (Exception e) {
			Assert.fail(e.getMessage());
		}
	}

	public boolean isHomePageDisplayed() {
		try {
			if (isDesktop()) {
				commonFunction.waitUntilElementLocated(driver, titleHome, intTimeOut);
				commonFunction.waitUntilElementLocated(driver, cboFrom, intTimeOut);
				commonFunction.waitUntilElementLocated(driver, cboTo, intTimeOut);
				return driver.findElement(btnFindFlight).isDisplayed();
			}
		} catch (Exception e) {
			Assert.fail("BlazeDemo home page is not displayed: " + e.getMessage());
		}
		return false;
	}

	public boolean isReservePageDisplayed(String from, String to) {
		try {
			if (isDesktop()) {
				WebDriverWait wait = new WebDriverWait(driver, Duration.ofSeconds(intTimeOut));
				wait.until(ExpectedConditions.titleContains("BlazeDemo - reserve"));
				commonFunction.waitUntilElementLocated(driver, titleReserve, intTimeOut);
				String reserveTitle = driver.findElement(titleReserve).getText();
				return reserveTitle.contains(from) && reserveTitle.contains(to);
			}
		} catch (Exception e) {
			Assert.fail("Reserve page is not displayed: " + e.getMessage());
		}
		return false;
	}

	public boolean isFlightTableDisplayed() {
		try {
			if (isDesktop()) {
				commonFunction.waitUntilElementLocated(driver, tableFlights, intTimeOut);
				List<WebElement> rows = driver.findElements(listFlightRows);
				System.out.println("Found " + rows.size() + " available flights.");
				return driver.findElement(tableFlights).isDisplayed() && rows.size() > 0;
			}
		} catch (Exception e) {
			Assert.fail("Flight list table is not displayed: " + e.getMessage());
		}
		return false;
	}

	private boolean isDesktop() {
		return System.getProperty("osName").trim().toLowerCase().contains("windows")
				|| System.getProperty("osName").trim().toLowerCase().contains("mac");
	}

}
