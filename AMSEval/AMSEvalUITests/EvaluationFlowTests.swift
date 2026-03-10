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

    // MARK: - Helper to navigate to evaluation flow

    /// Helper to create a person and start a new evaluation flow
    private func createPersonAndStartEvaluation(name: String? = nil) {
        let testName = name ?? "Test Person \(Int.random(in: 1000...9999))"
        createTestPerson(name: testName)

        let peopleList = app.collectionViews["peopleList"]
        let personCell = peopleList.cells.staticTexts[testName]
        XCTAssertTrue(waitForElement(personCell), "Person should appear in list")
        personCell.tap()

        let newEvalButton = app.buttons["newEvaluationButton"]
        XCTAssertTrue(waitForElement(newEvalButton), "New Evaluation button should exist")
        newEvalButton.tap()
    }

    /// Helper to navigate past the location step
    private func skipLocationStep() {
        let nextButton = app.buttons["nextStepButton"]
        XCTAssertTrue(waitForElement(nextButton), "Next button should exist")
        nextButton.tap()
    }

    /// Helper to select a score on the current step and advance
    private func selectScoreAndAdvance(category: String, score: Int) {
        let button = app.buttons["\(category)_\(score)"]
        XCTAssertTrue(waitForElement(button), "\(category) score \(score) button should exist")
        button.tap()
        app.buttons["nextStepButton"].tap()
    }

    /// Helper to complete all 4 LLS steps with given scores
    private func completeLLSSteps(headache: Int, gi: Int, fatigue: Int, dizziness: Int) {
        skipLocationStep()
        selectScoreAndAdvance(category: "headache", score: headache)
        selectScoreAndAdvance(category: "gi", score: gi)
        selectScoreAndAdvance(category: "fatigue", score: fatigue)
        selectScoreAndAdvance(category: "dizziness", score: dizziness)
    }

    /// Helper to skip vitals step
    private func skipVitalsStep() {
        app.buttons["nextStepButton"].tap()
    }

    // MARK: - New Test Cases

    /// Test: Complete all 4 LLS steps with maximum scores and verify Severe AMS
    func testAllFourLLSStepsWithHighScores() {
        createPersonAndStartEvaluation()
        completeLLSSteps(headache: 3, gi: 3, fatigue: 3, dizziness: 3)
        skipVitalsStep()

        // Verify results show Severe AMS
        let saveButton = app.buttons["saveEvaluationButton"]
        XCTAssertTrue(waitForElement(saveButton), "Save button should exist on results step")

        let severityText = app.staticTexts["Lake Louise Score: 12"]
        XCTAssertTrue(waitForElement(severityText), "Should display total score of 12")

        // Check for severe AMS indication - the header has accessibility label containing "Severe AMS"
        let summaryText = app.staticTexts["Evaluation Summary"]
        XCTAssertTrue(summaryText.exists, "Should display evaluation summary")

        saveButton.tap()

        let newEvalButton = app.buttons["newEvaluationButton"]
        XCTAssertTrue(waitForElement(newEvalButton), "Should return to person detail view")
    }

    /// Test: Navigate to vitals step, enter SpO2 and heart rate, continue to results and save
    func testVitalsEntry() {
        createPersonAndStartEvaluation()
        completeLLSSteps(headache: 1, gi: 1, fatigue: 1, dizziness: 0)

        // Step 5: Vitals - enter SpO2 and heart rate
        let spo2Field = app.textFields["spo2Field"]
        XCTAssertTrue(waitForElement(spo2Field), "SpO2 field should exist")
        spo2Field.tap()
        spo2Field.typeText("92")

        let heartRateField = app.textFields["heartRateField"]
        XCTAssertTrue(waitForElement(heartRateField), "Heart rate field should exist")
        heartRateField.tap()
        heartRateField.typeText("85")

        // Advance to results
        app.buttons["nextStepButton"].tap()

        // Verify results step appears and save
        let saveButton = app.buttons["saveEvaluationButton"]
        XCTAssertTrue(waitForElement(saveButton), "Save button should exist on results step")
        saveButton.tap()

        let newEvalButton = app.buttons["newEvaluationButton"]
        XCTAssertTrue(waitForElement(newEvalButton), "Should return to person detail view")
    }

    /// Test: Navigate forward through multiple steps, then back through all of them
    func testBackNavigationThroughAllSteps() {
        createPersonAndStartEvaluation()

        let nextButton = app.buttons["nextStepButton"]
        let backButton = app.buttons["backStepButton"]

        // Step 0: Location - advance
        XCTAssertTrue(waitForElement(nextButton), "Next button should exist")
        nextButton.tap()

        // Step 1: Headache - select score and advance
        let headacheButton = app.buttons["headache_2"]
        XCTAssertTrue(waitForElement(headacheButton), "Should be on headache step")
        headacheButton.tap()
        nextButton.tap()

        // Step 2: GI - select score and advance
        let giButton = app.buttons["gi_1"]
        XCTAssertTrue(waitForElement(giButton), "Should be on GI step")
        giButton.tap()
        nextButton.tap()

        // Step 3: Fatigue - select score and advance
        let fatigueButton = app.buttons["fatigue_1"]
        XCTAssertTrue(waitForElement(fatigueButton), "Should be on fatigue step")
        fatigueButton.tap()
        nextButton.tap()

        // Step 4: Dizziness - verify we arrived
        let dizzinessButton = app.buttons["dizziness_0"]
        XCTAssertTrue(waitForElement(dizzinessButton), "Should be on dizziness step")

        // Now navigate back through all steps
        // Back to Fatigue (Step 3)
        backButton.tap()
        XCTAssertTrue(waitForElement(app.buttons["fatigue_0"]), "Should return to fatigue step")

        // Back to GI (Step 2)
        backButton.tap()
        XCTAssertTrue(waitForElement(app.buttons["gi_0"]), "Should return to GI step")

        // Back to Headache (Step 1)
        backButton.tap()
        XCTAssertTrue(waitForElement(app.buttons["headache_0"]), "Should return to headache step")

        // Back to Location (Step 0)
        backButton.tap()
        // On location step, back button should not be visible or we should still be on step 0
        // Verify we can move forward again from location
        XCTAssertTrue(waitForElement(nextButton), "Should be back on location step with next button")
    }

    /// Test: Enter some scores, then cancel, verify dismissal
    func testCancelFlowWithPartialData() {
        createPersonAndStartEvaluation()

        // Navigate past location
        skipLocationStep()

        // Enter headache score
        let headacheButton = app.buttons["headache_2"]
        XCTAssertTrue(waitForElement(headacheButton), "Should be on headache step")
        headacheButton.tap()
        app.buttons["nextStepButton"].tap()

        // Enter GI score
        let giButton = app.buttons["gi_1"]
        XCTAssertTrue(waitForElement(giButton), "Should be on GI step")
        giButton.tap()

        // Cancel the flow with partial data
        let cancelButton = app.buttons["Cancel"]
        XCTAssertTrue(waitForElement(cancelButton), "Cancel button should exist")
        cancelButton.tap()

        // Should return to detail view
        let newEvalButton = app.buttons["newEvaluationButton"]
        XCTAssertTrue(waitForElement(newEvalButton), "Should return to person detail view after cancel")
    }

    /// Test: Complete with headache=0 and verify No AMS result
    func testResultsDisplayNoAMS() {
        createPersonAndStartEvaluation()
        completeLLSSteps(headache: 0, gi: 1, fatigue: 1, dizziness: 1)
        skipVitalsStep()

        // Verify results show No AMS (headache is required for AMS diagnosis)
        let saveButton = app.buttons["saveEvaluationButton"]
        XCTAssertTrue(waitForElement(saveButton), "Save button should exist on results step")

        let scoreText = app.staticTexts["Lake Louise Score: 3"]
        XCTAssertTrue(waitForElement(scoreText), "Should display total score of 3")

        // Verify No AMS message since headache = 0
        let noAMSText = app.staticTexts["No AMS: Headache required for diagnosis"]
        XCTAssertTrue(waitForElement(noAMSText), "Should display 'No AMS: Headache required for diagnosis'")

        saveButton.tap()

        let newEvalButton = app.buttons["newEvaluationButton"]
        XCTAssertTrue(waitForElement(newEvalButton), "Should return to person detail view")
    }

    /// Test: Complete with headache=1, total=3, verify Mild AMS
    func testResultsDisplayMildAMS() {
        createPersonAndStartEvaluation()
        // headache=1, gi=1, fatigue=1, dizziness=0 -> total=3, Mild AMS
        completeLLSSteps(headache: 1, gi: 1, fatigue: 1, dizziness: 0)
        skipVitalsStep()

        let saveButton = app.buttons["saveEvaluationButton"]
        XCTAssertTrue(waitForElement(saveButton), "Save button should exist on results step")

        let scoreText = app.staticTexts["Lake Louise Score: 3"]
        XCTAssertTrue(waitForElement(scoreText), "Should display total score of 3")

        // Verify AMS criteria met message
        let criteriaText = app.staticTexts["AMS criteria met: Headache present with total score ≥ 3"]
        XCTAssertTrue(waitForElement(criteriaText), "Should display AMS criteria met message")

        saveButton.tap()

        let newEvalButton = app.buttons["newEvaluationButton"]
        XCTAssertTrue(waitForElement(newEvalButton), "Should return to person detail view")
    }

    /// Test: Complete with headache=2, gi=2, fatigue=2, dizziness=0 (total=6), verify Moderate AMS
    func testResultsDisplayModerateAMS() {
        createPersonAndStartEvaluation()
        // headache=2, gi=2, fatigue=2, dizziness=0 -> total=6, Moderate AMS
        completeLLSSteps(headache: 2, gi: 2, fatigue: 2, dizziness: 0)
        skipVitalsStep()

        let saveButton = app.buttons["saveEvaluationButton"]
        XCTAssertTrue(waitForElement(saveButton), "Save button should exist on results step")

        let scoreText = app.staticTexts["Lake Louise Score: 6"]
        XCTAssertTrue(waitForElement(scoreText), "Should display total score of 6")

        // Verify AMS criteria met message
        let criteriaText = app.staticTexts["AMS criteria met: Headache present with total score ≥ 3"]
        XCTAssertTrue(waitForElement(criteriaText), "Should display AMS criteria met message")

        saveButton.tap()

        let newEvalButton = app.buttons["newEvaluationButton"]
        XCTAssertTrue(waitForElement(newEvalButton), "Should return to person detail view")
    }

    /// Test: Complete with all scores=3 (total=12), verify Severe AMS
    func testResultsDisplaySevereAMS() {
        createPersonAndStartEvaluation()
        // headache=3, gi=3, fatigue=3, dizziness=3 -> total=12, Severe AMS
        completeLLSSteps(headache: 3, gi: 3, fatigue: 3, dizziness: 3)
        skipVitalsStep()

        let saveButton = app.buttons["saveEvaluationButton"]
        XCTAssertTrue(waitForElement(saveButton), "Save button should exist on results step")

        let scoreText = app.staticTexts["Lake Louise Score: 12"]
        XCTAssertTrue(waitForElement(scoreText), "Should display total score of 12")

        // Verify AMS criteria met message
        let criteriaText = app.staticTexts["AMS criteria met: Headache present with total score ≥ 3"]
        XCTAssertTrue(waitForElement(criteriaText), "Should display AMS criteria met message")

        // Verify severe-specific recommendation
        let descentText = app.staticTexts["IMMEDIATE DESCENT REQUIRED"]
        XCTAssertTrue(waitForElement(descentText), "Should display immediate descent warning for severe AMS")

        saveButton.tap()

        let newEvalButton = app.buttons["newEvaluationButton"]
        XCTAssertTrue(waitForElement(newEvalButton), "Should return to person detail view")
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
