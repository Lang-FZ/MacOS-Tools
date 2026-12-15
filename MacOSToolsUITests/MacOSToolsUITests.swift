import XCTest

final class MacOSToolsUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchEnvironment["APP_LANGUAGE"] = "zh-Hans"
        app.launch()
    }

    override func tearDownWithError() throws {
        app.terminate()
        app = nil
    }

    func testOpenPage() {
        XCTAssertTrue(app.windows.firstMatch.waitForExistence(timeout: 10))
        XCTAssertTrue(element(identifier: "tool.csvStats").waitForExistence(timeout: 10))
    }

    func testClickIntoSubpage() {
        let tool = element(identifier: "tool.csvStats")
        XCTAssertTrue(tool.waitForExistence(timeout: 10))
        tool.click()
        XCTAssertTrue(app.staticTexts["选择 CSV 文件开始统计"].waitForExistence(timeout: 10))
    }

    func testSwitchToSettings() {
        let settingsTab = element(identifier: "tab.settings")
        if settingsTab.waitForExistence(timeout: 1) {
            settingsTab.click()
        } else {
            let segment = app.segmentedControls.buttons["设置"].firstMatch
            XCTAssertTrue(segment.waitForExistence(timeout: 10))
            segment.click()
        }

        XCTAssertTrue(element(identifier: "settings.languagePicker").waitForExistence(timeout: 10))
    }

    private func element(identifier: String) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: identifier).firstMatch
    }
}
