import XCTest

/// Base class for AMS Eval UI tests
class AMSEvalUITests: XCTestCase {
    var app: XCUIApplication!

    override func setUp() {
        super.setUp()
        continueAfterFailure = false

        app = XCUIApplication()
        app.launchArguments = ["--uitesting"]
        app.launch()
    }

    override func tearDown() {
        app = nil
        super.tearDown()
    }

    // MARK: - Helper Methods

    /// Wait for an element to exist with timeout
    func waitForElement(_ element: XCUIElement, timeout: TimeInterval = 5) -> Bool {
        element.waitForExistence(timeout: timeout)
    }

    /// Tap a tab bar item by identifier
    func tapTab(_ identifier: String) {
        let tab = app.tabBars.buttons[identifier]
        XCTAssertTrue(waitForElement(tab), "Tab \(identifier) should exist")
        tab.tap()
    }

    /// Navigate to People tab
    func navigateToPeopleTab() {
        tapTab("peopleTab")
    }

    /// Navigate to Quick Eval tab
    func navigateToQuickEvalTab() {
        tapTab("quickEvalTab")
    }

    /// Navigate to Reference tab
    func navigateToReferenceTab() {
        tapTab("referenceTab")
    }

    /// Navigate to Settings tab
    func navigateToSettingsTab() {
        tapTab("settingsTab")
    }
}
