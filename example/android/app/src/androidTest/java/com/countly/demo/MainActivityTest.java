package com.countly.demo;

import androidx.test.platform.app.InstrumentationRegistry;
import org.junit.Test;
import org.junit.runner.RunWith;
import org.junit.runners.Parameterized;
import org.junit.runners.Parameterized.Parameters;
import pl.leancode.patrol.PatrolJUnitRunner;

/**
 * Runs every Dart integration test as its own instrumentation test, so the orchestrator gives each one a new app process.
 */
@RunWith(Parameterized.class)
public class MainActivityTest {
    private final String dartTestName;

    /**
     * Lists the Dart tests of the bundle, which become the parameters of this class.
     */
    @Parameters(name = "{0}")
    public static Object[] testCases() {
        PatrolJUnitRunner instrumentation = (PatrolJUnitRunner) InstrumentationRegistry.getInstrumentation();
        instrumentation.setUp(MainActivity.class);
        instrumentation.waitForPatrolAppService();
        return instrumentation.listDartTests();
    }

    /**
     * Creates the test case for one Dart test.
     */
    public MainActivityTest(String dartTestName) {
        this.dartTestName = dartTestName;
    }

    /**
     * Asks the app to run this Dart test and waits for its result. runDartTest fails this test itself when the Dart
     * test fails, so the method has no assert of its own.
     */
    @Test
    @SuppressWarnings("PMD.JUnitTestsShouldIncludeAssert")
    public void runDartTest() {
        PatrolJUnitRunner instrumentation = (PatrolJUnitRunner) InstrumentationRegistry.getInstrumentation();
        instrumentation.runDartTest(dartTestName);
    }
}
