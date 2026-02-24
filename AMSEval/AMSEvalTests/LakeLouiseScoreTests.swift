import XCTest
@testable import AMSEval

final class LakeLouiseScoreTests: XCTestCase {

    // MARK: - Total Score Tests

    func testTotalScore_AllZeros_ReturnsZero() {
        let score = LakeLouiseScore(headache: 0, gastrointestinal: 0, fatigue: 0, dizziness: 0)
        XCTAssertEqual(score.totalScore, 0)
    }

    func testTotalScore_AllThrees_ReturnsTwelve() {
        let score = LakeLouiseScore(headache: 3, gastrointestinal: 3, fatigue: 3, dizziness: 3)
        XCTAssertEqual(score.totalScore, 12)
    }

    func testTotalScore_MixedValues_ReturnsCorrectSum() {
        let score = LakeLouiseScore(headache: 2, gastrointestinal: 1, fatigue: 1, dizziness: 0)
        XCTAssertEqual(score.totalScore, 4)
    }

    // MARK: - AMS Diagnosis Tests

    func testHasAMS_NoHeadache_ReturnsFalse() {
        let score = LakeLouiseScore(headache: 0, gastrointestinal: 3, fatigue: 3, dizziness: 3)
        XCTAssertFalse(score.hasAMS)
    }

    func testHasAMS_HeadacheButLowTotal_ReturnsFalse() {
        let score = LakeLouiseScore(headache: 1, gastrointestinal: 0, fatigue: 0, dizziness: 0)
        XCTAssertFalse(score.hasAMS)
    }

    func testHasAMS_HeadacheAndTotalThree_ReturnsTrue() {
        let score = LakeLouiseScore(headache: 1, gastrointestinal: 1, fatigue: 1, dizziness: 0)
        XCTAssertTrue(score.hasAMS)
    }

    func testHasAMS_HeadacheTwoAndTotalFour_ReturnsTrue() {
        let score = LakeLouiseScore(headache: 2, gastrointestinal: 1, fatigue: 1, dizziness: 0)
        XCTAssertTrue(score.hasAMS)
    }

    // MARK: - Severity Tests

    func testSeverity_NoAMS_ReturnsNone() {
        let score = LakeLouiseScore(headache: 0, gastrointestinal: 1, fatigue: 1, dizziness: 1)
        XCTAssertEqual(score.severity, .none)
    }

    func testSeverity_TotalTwo_ReturnsNone() {
        let score = LakeLouiseScore(headache: 1, gastrointestinal: 1, fatigue: 0, dizziness: 0)
        XCTAssertEqual(score.severity, .none)
    }

    func testSeverity_TotalThree_ReturnsMild() {
        let score = LakeLouiseScore(headache: 1, gastrointestinal: 1, fatigue: 1, dizziness: 0)
        XCTAssertEqual(score.severity, .mild)
    }

    func testSeverity_TotalFive_ReturnsMild() {
        let score = LakeLouiseScore(headache: 2, gastrointestinal: 1, fatigue: 1, dizziness: 1)
        XCTAssertEqual(score.severity, .mild)
    }

    func testSeverity_TotalSix_ReturnsModerate() {
        let score = LakeLouiseScore(headache: 2, gastrointestinal: 2, fatigue: 1, dizziness: 1)
        XCTAssertEqual(score.severity, .moderate)
    }

    func testSeverity_TotalNine_ReturnsModerate() {
        let score = LakeLouiseScore(headache: 3, gastrointestinal: 2, fatigue: 2, dizziness: 2)
        XCTAssertEqual(score.severity, .moderate)
    }

    func testSeverity_TotalTen_ReturnsSevere() {
        let score = LakeLouiseScore(headache: 3, gastrointestinal: 3, fatigue: 2, dizziness: 2)
        XCTAssertEqual(score.severity, .severe)
    }

    func testSeverity_TotalTwelve_ReturnsSevere() {
        let score = LakeLouiseScore(headache: 3, gastrointestinal: 3, fatigue: 3, dizziness: 3)
        XCTAssertEqual(score.severity, .severe)
    }

    // MARK: - Input Validation Tests

    func testInit_NegativeValues_ClampedToZero() {
        let score = LakeLouiseScore(headache: -1, gastrointestinal: -5, fatigue: -10, dizziness: -1)
        XCTAssertEqual(score.headache, 0)
        XCTAssertEqual(score.gastrointestinal, 0)
        XCTAssertEqual(score.fatigue, 0)
        XCTAssertEqual(score.dizziness, 0)
    }

    func testInit_ValuesAboveThree_ClampedToThree() {
        let score = LakeLouiseScore(headache: 4, gastrointestinal: 5, fatigue: 100, dizziness: 10)
        XCTAssertEqual(score.headache, 3)
        XCTAssertEqual(score.gastrointestinal, 3)
        XCTAssertEqual(score.fatigue, 3)
        XCTAssertEqual(score.dizziness, 3)
    }

    // MARK: - Description Tests

    func testHeadacheDescriptions_AllScoresHaveDescriptions() {
        for score in 0...3 {
            XCTAssertNotNil(LakeLouiseScore.headacheDescriptions[score])
        }
    }

    func testGIDescriptions_AllScoresHaveDescriptions() {
        for score in 0...3 {
            XCTAssertNotNil(LakeLouiseScore.gastrointestinalDescriptions[score])
        }
    }

    func testFatigueDescriptions_AllScoresHaveDescriptions() {
        for score in 0...3 {
            XCTAssertNotNil(LakeLouiseScore.fatigueDescriptions[score])
        }
    }

    func testDizzinessDescriptions_AllScoresHaveDescriptions() {
        for score in 0...3 {
            XCTAssertNotNil(LakeLouiseScore.dizzinessDescriptions[score])
        }
    }

    // MARK: - Codable Tests

    func testCodable_EncodesAndDecodesCorrectly() throws {
        let original = LakeLouiseScore(headache: 2, gastrointestinal: 1, fatigue: 3, dizziness: 0)
        let encoder = JSONEncoder()
        let decoder = JSONDecoder()

        let data = try encoder.encode(original)
        let decoded = try decoder.decode(LakeLouiseScore.self, from: data)

        XCTAssertEqual(decoded, original)
    }

    // MARK: - Equatable Tests

    func testEquatable_SameValues_ReturnsTrue() {
        let score1 = LakeLouiseScore(headache: 2, gastrointestinal: 1, fatigue: 1, dizziness: 0)
        let score2 = LakeLouiseScore(headache: 2, gastrointestinal: 1, fatigue: 1, dizziness: 0)
        XCTAssertEqual(score1, score2)
    }

    func testEquatable_DifferentValues_ReturnsFalse() {
        let score1 = LakeLouiseScore(headache: 2, gastrointestinal: 1, fatigue: 1, dizziness: 0)
        let score2 = LakeLouiseScore(headache: 1, gastrointestinal: 1, fatigue: 1, dizziness: 0)
        XCTAssertNotEqual(score1, score2)
    }
}
