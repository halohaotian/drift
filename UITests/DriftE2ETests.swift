import XCTest

/// E2E smoke tests for Drift. Run on iPhone 11 Pro Max simulator.
final class DriftE2ETests: XCTestCase {

    override func setUp() {
        super.setUp()
        continueAfterFailure = false
    }

    func test_01_launchShowsTodayQuestionAndCompose() throws {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.staticTexts["drift"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["today's question"].exists)
        XCTAssertTrue(app.staticTexts["write a sentence or two…"].exists)
        XCTAssertTrue(app.buttons["send"].exists)
        XCTAssertFalse(app.tabBars.firstMatch.exists, "Drift must not have a tab bar")

        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = "01-home"
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    func test_02_pastEntriesButtonTappable() throws {
        let app = XCUIApplication()
        app.launch()

        let pastButton = app.buttons["Past entries"]
        XCTAssertTrue(pastButton.waitForExistence(timeout: 3))
        pastButton.tap()

        // Either empty state or past screen heading should be present
        let hasEmpty = app.staticTexts["today is a fresh page."].waitForExistence(timeout: 3)
        let hasPast  = app.staticTexts["past"].waitForExistence(timeout: 1)
        XCTAssertTrue(hasEmpty || hasPast, "Past entries screen should be reachable")

        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = "02-past"
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    func test_03_sendDisabledWhenEmpty() throws {
        let app = XCUIApplication()
        app.launch()

        let send = app.buttons["send"]
        XCTAssertTrue(send.waitForExistence(timeout: 3))
        XCTAssertFalse(send.isEnabled, "Send must be disabled when input is empty")
    }

    func test_04_typingEnablesSend() throws {
        let app = XCUIApplication()
        app.launch()

        let send = app.buttons["send"]
        XCTAssertTrue(send.waitForExistence(timeout: 3))
        XCTAssertFalse(send.isEnabled)

        let compose = app.textViews.firstMatch
        compose.tap()
        compose.typeText("a quick reflection")

        XCTAssertTrue(send.isEnabled, "Send should be enabled with non-empty input")

        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = "03-typed"
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
