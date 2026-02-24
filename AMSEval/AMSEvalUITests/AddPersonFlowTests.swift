import XCTest

/// UI tests for adding a new person
final class AddPersonFlowTests: AMSEvalUITests {

    /// Test: User can add a new person via People tab
    func testAddPersonFlow() {
        // Navigate to People tab
        navigateToPeopleTab()

        // Tap Add button
        let addButton = app.buttons["addPersonButton"]
        XCTAssertTrue(waitForElement(addButton), "Add person button should exist")
        addButton.tap()

        // Verify sheet appeared
        let nameField = app.textFields["personNameField"]
        XCTAssertTrue(waitForElement(nameField), "Name field should appear in sheet")

        // Enter name
        let testName = "Test Person \(Int.random(in: 1000...9999))"
        nameField.tap()
        nameField.typeText(testName)

        // Tap Save
        let saveButton = app.buttons["savePersonButton"]
        XCTAssertTrue(saveButton.exists, "Save button should exist")
        saveButton.tap()

        // Verify sheet dismissed and person appears in list
        let peopleList = app.collectionViews["peopleList"]
        XCTAssertTrue(waitForElement(peopleList), "People list should exist")

        // The person should appear in the list
        let personCell = peopleList.cells.staticTexts[testName]
        XCTAssertTrue(waitForElement(personCell, timeout: 3), "New person should appear in list")
    }

    /// Test: Save button is disabled when name is empty
    func testSaveButtonDisabledWithEmptyName() {
        navigateToPeopleTab()

        let addButton = app.buttons["addPersonButton"]
        XCTAssertTrue(waitForElement(addButton), "Add person button should exist")
        addButton.tap()

        // Verify save button is disabled initially
        let saveButton = app.buttons["savePersonButton"]
        XCTAssertTrue(waitForElement(saveButton), "Save button should exist")
        XCTAssertFalse(saveButton.isEnabled, "Save button should be disabled when name is empty")
    }

    /// Test: Save button becomes enabled when name is entered
    func testSaveButtonEnabledWithName() {
        navigateToPeopleTab()

        let addButton = app.buttons["addPersonButton"]
        addButton.tap()

        let nameField = app.textFields["personNameField"]
        XCTAssertTrue(waitForElement(nameField), "Name field should appear")

        nameField.tap()
        nameField.typeText("Valid Name")

        let saveButton = app.buttons["savePersonButton"]
        XCTAssertTrue(saveButton.isEnabled, "Save button should be enabled after entering name")
    }

    /// Test: Cancel dismisses sheet without saving
    func testCancelDismissesSheet() {
        navigateToPeopleTab()

        let addButton = app.buttons["addPersonButton"]
        addButton.tap()

        let nameField = app.textFields["personNameField"]
        XCTAssertTrue(waitForElement(nameField), "Name field should appear")

        // Tap Cancel
        let cancelButton = app.buttons["Cancel"]
        XCTAssertTrue(cancelButton.exists, "Cancel button should exist")
        cancelButton.tap()

        // Verify sheet is dismissed
        XCTAssertFalse(nameField.exists, "Sheet should be dismissed")
    }
}
