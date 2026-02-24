import XCTest
@testable import AMSEval

final class EvaluationTests: XCTestCase {

    // MARK: - Computed Properties Tests

    func testTotalScore_DelegatesToLakeLouiseScore() {
        let lls = LakeLouiseScore(headache: 2, gastrointestinal: 1, fatigue: 1, dizziness: 0)
        let evaluation = Evaluation(lakeLouiseScore: lls)
        XCTAssertEqual(evaluation.totalScore, 4)
    }

    func testSeverity_DelegatesToLakeLouiseScore() {
        let lls = LakeLouiseScore(headache: 2, gastrointestinal: 2, fatigue: 2, dizziness: 1)
        let evaluation = Evaluation(lakeLouiseScore: lls)
        XCTAssertEqual(evaluation.severity, .moderate)
    }

    func testHasAMS_DelegatesToLakeLouiseScore() {
        let lls = LakeLouiseScore(headache: 1, gastrointestinal: 1, fatigue: 1, dizziness: 0)
        let evaluation = Evaluation(lakeLouiseScore: lls)
        XCTAssertTrue(evaluation.hasAMS)
    }

    // MARK: - Formatted Date Tests

    func testFormattedTimestamp_ReturnsFormattedString() {
        let evaluation = Evaluation()
        XCTAssertFalse(evaluation.formattedTimestamp.isEmpty)
    }

    func testFormattedDate_ReturnsFormattedString() {
        let evaluation = Evaluation()
        XCTAssertFalse(evaluation.formattedDate.isEmpty)
    }

    func testFormattedTime_ReturnsFormattedString() {
        let evaluation = Evaluation()
        XCTAssertFalse(evaluation.formattedTime.isEmpty)
    }

    // MARK: - Recommendations Tests

    func testRecommendations_NoAMS_ReturnsNormalRecommendations() {
        let lls = LakeLouiseScore(headache: 0, gastrointestinal: 0, fatigue: 0, dizziness: 0)
        let evaluation = Evaluation(lakeLouiseScore: lls)
        let recommendations = evaluation.recommendations
        XCTAssertFalse(recommendations.isEmpty)
        XCTAssertTrue(recommendations.contains { $0.contains("Continue normal activities") })
    }

    func testRecommendations_MildAMS_ReturnsMildRecommendations() {
        let lls = LakeLouiseScore(headache: 1, gastrointestinal: 1, fatigue: 1, dizziness: 0)
        let evaluation = Evaluation(lakeLouiseScore: lls)
        let recommendations = evaluation.recommendations
        XCTAssertTrue(recommendations.contains { $0.contains("Do not ascend") })
    }

    func testRecommendations_ModerateAMS_ReturnsModerateRecommendations() {
        let lls = LakeLouiseScore(headache: 2, gastrointestinal: 2, fatigue: 2, dizziness: 1)
        let evaluation = Evaluation(lakeLouiseScore: lls)
        let recommendations = evaluation.recommendations
        XCTAssertTrue(recommendations.contains { $0.contains("descent") || $0.contains("Descent") })
    }

    func testRecommendations_SevereAMS_ReturnsSevereRecommendations() {
        let lls = LakeLouiseScore(headache: 3, gastrointestinal: 3, fatigue: 2, dizziness: 2)
        let evaluation = Evaluation(lakeLouiseScore: lls)
        let recommendations = evaluation.recommendations
        XCTAssertTrue(recommendations.contains { $0.contains("IMMEDIATE") || $0.contains("emergency") })
    }

    // MARK: - Initialization Tests

    func testInit_DefaultValues_SetsCorrectDefaults() {
        let evaluation = Evaluation()
        XCTAssertNotNil(evaluation.id)
        XCTAssertNil(evaluation.person)
        XCTAssertNil(evaluation.location)
        XCTAssertNil(evaluation.notes)
        XCTAssertEqual(evaluation.lakeLouiseScore.totalScore, 0)
    }

    func testInit_WithAllValues_SetsCorrectly() {
        let vitals = Vitals(spo2: 85, heartRate: 92)
        let lls = LakeLouiseScore(headache: 2, gastrointestinal: 1, fatigue: 1, dizziness: 0)
        let location = LocationData(altitude: 4500)

        let evaluation = Evaluation(
            location: location,
            vitals: vitals,
            lakeLouiseScore: lls,
            notes: "Test notes"
        )

        XCTAssertEqual(evaluation.vitals.spo2, 85)
        XCTAssertEqual(evaluation.vitals.heartRate, 92)
        XCTAssertEqual(evaluation.lakeLouiseScore.headache, 2)
        XCTAssertEqual(evaluation.location?.altitude, 4500)
        XCTAssertEqual(evaluation.notes, "Test notes")
    }
}
