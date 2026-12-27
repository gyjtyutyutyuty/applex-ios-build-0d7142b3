import XCTest

final class SmokeUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testGateShowsBrand() {
        let app = XCUIApplication()
        app.launchArguments = ["-APPLEX_UI_TEST", "1"]
        app.launch()

        let wordmark = app.staticTexts["APPLEX"]
        XCTAssertTrue(wordmark.waitForExistence(timeout: 12), "wordmark missing")

        let field = app.textFields["APPLEX-XXXX-XXXX-XXXX"]
        XCTAssertTrue(field.waitForExistence(timeout: 12), "key field missing")

        field.tap()
        field.typeText("APPLEX-DEMO-2026-0001")
        XCTAssertFalse(app.buttons["Activar key"].isEnabled == false)
    }
}
