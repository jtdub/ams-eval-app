import XCTest
@testable import AMSEval

final class VitalsTests: XCTestCase {

    // MARK: - Initialization Tests

    func testInit_DefaultValues_AllNil() {
        let vitals = Vitals()
        XCTAssertNil(vitals.spo2)
        XCTAssertNil(vitals.heartRate)
    }

    func testInit_ValidSpO2_SetsCorrectly() {
        let vitals = Vitals(spo2: 95)
        XCTAssertEqual(vitals.spo2, 95)
    }

    func testInit_ValidHeartRate_SetsCorrectly() {
        let vitals = Vitals(heartRate: 72)
        XCTAssertEqual(vitals.heartRate, 72)
    }

    // MARK: - SpO2 Validation Tests

    func testInit_SpO2BelowZero_ClampedToZero() {
        let vitals = Vitals(spo2: -10)
        XCTAssertEqual(vitals.spo2, 0)
    }

    func testInit_SpO2AboveHundred_ClampedToHundred() {
        let vitals = Vitals(spo2: 150)
        XCTAssertEqual(vitals.spo2, 100)
    }

    func testInit_SpO2AtBoundaries_SetsCorrectly() {
        let vitalsMin = Vitals(spo2: 0)
        let vitalsMax = Vitals(spo2: 100)
        XCTAssertEqual(vitalsMin.spo2, 0)
        XCTAssertEqual(vitalsMax.spo2, 100)
    }

    // MARK: - Heart Rate Validation Tests

    func testInit_HeartRateBelowMin_ClampedToMin() {
        let vitals = Vitals(heartRate: 10)
        XCTAssertEqual(vitals.heartRate, 20)
    }

    func testInit_HeartRateAboveMax_ClampedToMax() {
        let vitals = Vitals(heartRate: 400)
        XCTAssertEqual(vitals.heartRate, 300)
    }

    func testInit_HeartRateAtBoundaries_SetsCorrectly() {
        let vitalsMin = Vitals(heartRate: 20)
        let vitalsMax = Vitals(heartRate: 300)
        XCTAssertEqual(vitalsMin.heartRate, 20)
        XCTAssertEqual(vitalsMax.heartRate, 300)
    }

    // MARK: - HasData Tests

    func testHasData_NoData_ReturnsFalse() {
        let vitals = Vitals()
        XCTAssertFalse(vitals.hasData)
    }

    func testHasData_OnlySpO2_ReturnsTrue() {
        let vitals = Vitals(spo2: 92)
        XCTAssertTrue(vitals.hasData)
    }

    func testHasData_OnlyHeartRate_ReturnsTrue() {
        let vitals = Vitals(heartRate: 80)
        XCTAssertTrue(vitals.hasData)
    }

    func testHasData_BothValues_ReturnsTrue() {
        let vitals = Vitals(spo2: 92, heartRate: 80)
        XCTAssertTrue(vitals.hasData)
    }

    // MARK: - Expected SpO2 Range Tests

    func testExpectedSpO2Range_SeaLevel_Returns95to100() {
        let range = Vitals.expectedSpO2Range(forAltitude: 0)
        XCTAssertEqual(range, 95...100)
    }

    func testExpectedSpO2Range_2500m_Returns92to96() {
        let range = Vitals.expectedSpO2Range(forAltitude: 2500)
        XCTAssertEqual(range, 92...96)
    }

    func testExpectedSpO2Range_4500m_Returns80to88() {
        let range = Vitals.expectedSpO2Range(forAltitude: 4500)
        XCTAssertEqual(range, 80...88)
    }

    func testExpectedSpO2Range_HighAltitude_Returns75to85() {
        let range = Vitals.expectedSpO2Range(forAltitude: 6000)
        XCTAssertEqual(range, 75...85)
    }

    func testExpectedSpO2Range_BetweenRanges_ReturnsLowerRange() {
        // At 2200m should return the 2000m range
        let range = Vitals.expectedSpO2Range(forAltitude: 2200)
        XCTAssertEqual(range, 93...97)
    }

    // MARK: - SpO2 Concerning Tests

    func testIsSpO2Concerning_NilSpO2_ReturnsFalse() {
        let vitals = Vitals()
        XCTAssertFalse(vitals.isSpO2Concerning(atAltitude: 4000))
    }

    func testIsSpO2Concerning_NormalAtAltitude_ReturnsFalse() {
        let vitals = Vitals(spo2: 85)
        XCTAssertFalse(vitals.isSpO2Concerning(atAltitude: 4500))
    }

    func testIsSpO2Concerning_LowAtAltitude_ReturnsTrue() {
        let vitals = Vitals(spo2: 70)
        XCTAssertTrue(vitals.isSpO2Concerning(atAltitude: 4500))
    }

    func testIsSpO2Concerning_NoAltitude_Below75Concerning() {
        let vitals = Vitals(spo2: 74)
        XCTAssertTrue(vitals.isSpO2Concerning(atAltitude: nil))
    }

    func testIsSpO2Concerning_NoAltitude_75NotConcerning() {
        let vitals = Vitals(spo2: 75)
        XCTAssertFalse(vitals.isSpO2Concerning(atAltitude: nil))
    }

    // MARK: - Codable Tests

    func testCodable_EncodesAndDecodesCorrectly() throws {
        let original = Vitals(spo2: 92, heartRate: 78)
        let encoder = JSONEncoder()
        let decoder = JSONDecoder()

        let data = try encoder.encode(original)
        let decoded = try decoder.decode(Vitals.self, from: data)

        XCTAssertEqual(decoded, original)
    }

    func testCodable_NilValues_EncodesAndDecodesCorrectly() throws {
        let original = Vitals()
        let encoder = JSONEncoder()
        let decoder = JSONDecoder()

        let data = try encoder.encode(original)
        let decoded = try decoder.decode(Vitals.self, from: data)

        XCTAssertEqual(decoded, original)
    }

    // MARK: - Equatable Tests

    func testEquatable_SameValues_ReturnsTrue() {
        let vitals1 = Vitals(spo2: 92, heartRate: 78)
        let vitals2 = Vitals(spo2: 92, heartRate: 78)
        XCTAssertEqual(vitals1, vitals2)
    }

    func testEquatable_DifferentValues_ReturnsFalse() {
        let vitals1 = Vitals(spo2: 92, heartRate: 78)
        let vitals2 = Vitals(spo2: 90, heartRate: 78)
        XCTAssertNotEqual(vitals1, vitals2)
    }
}
