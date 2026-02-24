import XCTest

/// UI tests for the evaluation flow
final class EvaluationFlowTests: AMSEvalUITests {

    /// Helper to create a test person
    private func createTestPerson(name: String = "Eval Test Person") {
        navigateToPeopleTab()

        let addButton = app.buttons["addPersonButton"]
        XCTAssertTrue(waitForElement(addButton), "Add person button should exist")
        addButton.tap()

        let nameField = app.textFields["personNameField"]
        XCTAssertTrue(waitForElement(nameField), "Name field should appear")
        nameField.tap()
        nameField.typeText(name)

        let saveButton = app.buttons["savePersonButton"]
        saveButton.tap()

        // Wait for sheet to dismiss
        XCTAssertTrue(waitForElement(app.collectionViews["peopleList"]), "Should return to people list")
    }

    /// Test: Complete evaluation flow from person detail
    func testCompleteEvaluationFlow() {
        let testName = "Eval Person \(Int.random(in: 1000...9999))"
        createTestPerson(name: testName)

        // Tap on the person to navigate to detail
        let peopleList = app.collectionViews["peopleList"]
        let personCell = peopleList.cells.staticTexts[testName]
        XCTAssertTrue(waitForElement(personCell), "Person should appear in list")
        personCell.tap()

        // Tap New Evaluation button
        let newEvalButton = app.buttons["newEvaluationButton"]
        XCTAssertTrue(waitForElement(newEvalButton), "New Evaluation button should exist")
        newEvalButton.tap()

        // Step 0: Location - just tap Next
        let nextButton = app.buttons["nextStepButton"]
        XCTAssertTrue(waitForElement(nextButton), "Next button should exist")
        nextButton.tap()

        // Step 1: Headache - select score 1
        let headacheScore1 = app.buttons["headache_1"]
        XCTAssertTrue(waitForElement(headacheScore1), "Headache score 1 button should exist")
        headacheScore1.tap()
        nextButton.tap()

        // Step 2: GI - select score 0
        let giScore0 = app.buttons["gi_0"]
        XCTAssertTrue(waitForElement(giScore0), "GI score 0 button should exist")
        giScore0.tap()
        nextButton.tap()

        // Step 3: Fatigue - select score 1
        let fatigueScore1 = app.buttons["fatigue_1"]
        XCTAssertTrue(waitForElement(fatigueScore1), "Fatigue score 1 button should exist")
        fatigueScore1.tap()
        nextButton.tap()

        // Step 4: Dizziness - select score 1
        let dizzinessScore1 = app.buttons["dizziness_1"]
        XCTAssertTrue(waitForElement(dizzinessScore1), "Dizziness score 1 button should exist")
        dizzinessScore1.tap()
        nextButton.tap()

        // Step 5: Vitals - just skip
        nextButton.tap()

        // Step 6: Results - tap Save
        let saveButton = app.buttons["saveEvaluationButton"]
        XCTAssertTrue(waitForElement(saveButton), "Save button should exist on results step")
        saveButton.tap()

        // Verify evaluation was saved by checking we return to detail view
        XCTAssertTrue(waitForElement(newEvalButton), "Should return to person detail view")
    }

    /// Test: Navigation back button works
    func testBackButtonNavigation() {
        let testName = "Back Test \(Int.random(in: 1000...9999))"
        createTestPerson(name: testName)

        let peopleList = app.collectionViews["peopleList"]
        let personCell = peopleList.cells.staticTexts[testName]
        personCell.tap()

        let newEvalButton = app.buttons["newEvaluationButton"]
        XCTAssertTrue(waitForElement(newEvalButton), "New Evaluation button should exist")
        newEvalButton.tap()

        // Navigate forward two steps
        let nextButton = app.buttons["nextStepButton"]
        XCTAssertTrue(waitForElement(nextButton), "Next button should exist")
        nextButton.tap()

        let headacheScore0 = app.buttons["headache_0"]
        XCTAssertTrue(waitForElement(headacheScore0), "Should be on headache step")
        nextButton.tap()

        let giScore0 = app.buttons["gi_0"]
        XCTAssertTrue(waitForElement(giScore0), "Should be on GI step")

        // Navigate back
        let backButton = app.buttons["backStepButton"]
        XCTAssertTrue(backButton.exists, "Back button should exist")
        backButton.tap()

        // Should be back on headache step
        XCTAssertTrue(waitForElement(headacheScore0), "Should return to headache step")
    }

    /// Test: Cancel evaluation dismisses flow
    func testCancelEvaluationFlow() {
        let testName = "Cancel Test \(Int.random(in: 1000...9999))"
        createTestPerson(name: testName)

        let peopleList = app.collectionViews["peopleList"]
        let personCell = peopleList.cells.staticTexts[testName]
        personCell.tap()

        let newEvalButton = app.buttons["newEvaluationButton"]
        XCTAssertTrue(waitForElement(newEvalButton), "New Evaluation button should exist")
        newEvalButton.tap()

        // Cancel the flow
        let cancelButton = app.buttons["Cancel"]
        XCTAssertTrue(waitForElement(cancelButton), "Cancel button should exist")
        cancelButton.tap()

        // Should return to detail view
        XCTAssertTrue(waitForElement(newEvalButton), "Should return to person detail view")
    }
}
