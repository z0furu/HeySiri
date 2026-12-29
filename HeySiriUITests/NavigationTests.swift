import XCTest

final class NavigationTests: XCTestCase {
    @MainActor
    func testToolIntentsNavigation() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launch()
        let home = app.navigationBars["HeySiri"]
        XCTAssertTrue(home.waitForExistence(timeout: 15))
        let row = app.cells["capability.01"]
        XCTAssertTrue(row.waitForExistence(timeout: 5))
        capture("01-home")
        row.tap()
        let detail = app.navigationBars["01 Tool Intents"]
        XCTAssertTrue(detail.waitForExistence(timeout: 5))
        capture("02-tool-intents")
        detail.buttons.firstMatch.tap()
        XCTAssertTrue(home.waitForExistence(timeout: 5))
        XCTAssertTrue(row.exists)
        XCTAssertEqual(app.state, .runningForeground)
    }

    @MainActor
    private func capture(_ name: String) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
