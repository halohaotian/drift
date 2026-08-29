import XCTest

final class DriftDeepLinkUITests: XCTestCase {
    override func setUp() {
        super.setUp()
        continueAfterFailure = false
    }

    func testColdLaunchShowsHomeView() {
        let app = XCUIApplication()
        app.launch()
        // Drift has no TabView — verify the app loads with its brand text
        XCTAssertTrue(app.staticTexts["drift"].waitForExistence(timeout: 20) ||
                      app.staticTexts["today's question"].waitForExistence(timeout: 5))
    }

    func testAppStaysRunning() {
        let app = XCUIApplication()
        app.launch()
        _ = app.wait(for: .runningForeground, timeout: 15)
        sleep(3)
        XCTAssertEqual(app.state, .runningForeground)
    }

    func testNoTabBarPresent() {
        let app = XCUIApplication()
        app.launch()
        sleep(3)
        XCTAssertFalse(app.tabBars.firstMatch.exists, "Drift should not have a tab bar")
    }
}
