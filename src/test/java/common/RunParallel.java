package common;

import org.testng.annotations.Test;

import io.cucumber.testng.CucumberOptions;
import io.cucumber.testng.AbstractTestNGCucumberTests;

@CucumberOptions(publish = false, features = {
		"src/test/resources/feature/BlazeDemoFindFlight.feature",
		"src/test/resources/feature/ManagementYoEdu.feature",
		"src/test/resources/feature/API_RestAssured.feature",
}
		, glue = { "common", "stepsDefinition" }
		, tags = " @blazedemo "
		// , dryRun = true
		, plugin = { "pretty",
				"summary",
				"junit:target/cucumber.xml",
				"html:target/cucumber/index.html",
				"json:target/cucumber.json",
		}, monochrome = true)

@Test
public class RunParallel extends AbstractTestNGCucumberTests {

}
