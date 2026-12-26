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

    /*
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

    func testFormatEmailList() {
        let tool = element(identifier: "tool.emailList")
        XCTAssertTrue(tool.waitForExistence(timeout: 10))
        tool.click()

        let input = element(identifier: "emailList.input")
        XCTAssertTrue(input.waitForExistence(timeout: 10))
        input.click()
        input.typeText("q@a.com\na@a.com\nc@q.com")

        let output = element(identifier: "emailList.output")
        XCTAssertTrue(output.waitForExistence(timeout: 10))
        let expectedOutput = "'q@a.com',\n'a@a.com',\n'c@q.com'"
        XCTAssertEqual(output.value as? String, expectedOutput)

        let clearButton = element(identifier: "emailList.clearButton")
        XCTAssertTrue(clearButton.waitForExistence(timeout: 10))
        clearButton.click()
        let app = XCUIApplication()
        app.activate()


        input.click()
        input.typeText("\"q@a.com\",\n\"a@a.com\",\n\"c@q.com\"")
        XCTAssertTrue(output.waitForExistence(timeout: 10))
        XCTAssertEqual(output.value as? String, expectedOutput)

        let toleranceInput = """
        11111111
        22222222
        33333333
        '44444444",
        "55555555",
        66666666,
        "77777777'
        "88888888"
        """
        let toleranceOutput = """
        '11111111',
        '22222222',
        '33333333',
        '44444444',
        '55555555',
        '66666666',
        '77777777',
        '88888888'
        """

        clearButton.click()
        input.click()
        input.typeText(toleranceInput)
        XCTAssertTrue(output.waitForExistence(timeout: 10))
        XCTAssertEqual(output.value as? String, toleranceOutput)
    }
     */

    func testEmailListComparison() {
        let tool = element(identifier: "tool.emailListComparison")
        XCTAssertTrue(tool.waitForExistence(timeout: 10))
        tool.click()

        let originalInput = element(identifier: "emailCompare.originalInput")
        let fetchedInput = element(identifier: "emailCompare.fetchedInput")
        XCTAssertTrue(originalInput.waitForExistence(timeout: 10))
        XCTAssertTrue(fetchedInput.waitForExistence(timeout: 10))

        originalInput.click()
        originalInput.typeText("""
        "A@Example.com",
        'b@example.com'
        "c@example.com",
        d@example.com
        e@example.com
        """)

        fetchedInput.click()
        fetchedInput.typeText("""
        A@Example.com
        "B@Example.com"
        'c@example.com'
        """)

        let missing = element(identifier: "emailCompare.missingOutput")
        XCTAssertTrue(missing.waitForExistence(timeout: 10))
        XCTAssertEqual(
            missing.value as? String,
            "b@example.com\nd@example.com\ne@example.com"
        )
    }

    private func element(identifier: String) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: identifier).firstMatch
    }
}
