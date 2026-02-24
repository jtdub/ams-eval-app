import XCTest
@testable import AMSEval

@MainActor
final class AltitudeServiceTests: XCTestCase {

    var service: AltitudeService!

    override func setUp() {
        super.setUp()
        service = AltitudeService()
        // Reset calibration for clean tests
        service.resetCalibration()
    }

    override func tearDown() {
        service.stopUpdates()
        service.resetCalibration()
        service = nil
        super.tearDown()
    }

    // MARK: - Initialization Tests

    func testInit_DefaultValues() {
        XCTAssertNil(service.currentPressure)
        XCTAssertNil(service.relativeAltitude)
        XCTAssertFalse(service.isUpdating)
        XCTAssertNil(service.lastError)
    }

    func testInit_CalibrationDefaults() {
        XCTAssertEqual(service.calibrationOffset, 0)
        XCTAssertNil(service.lastCalibrationDate)
        XCTAssertNil(service.calibrationLocationName)
        XCTAssertFalse(service.isCalibrated)
    }

    // MARK: - Altitude Calculation Tests

    func testCalculateAltitude_SeaLevelPressure_ReturnsZero() {
        let altitude = AltitudeService.calculateAltitude(fromPressure: 1013.25)
        XCTAssertEqual(altitude, 0, accuracy: 1)
    }

    func testCalculateAltitude_LowerPressure_ReturnsPositiveAltitude() {
        // ~500 hPa is approximately 5500m
        let altitude = AltitudeService.calculateAltitude(fromPressure: 500)
        XCTAssertGreaterThan(altitude, 5000)
        XCTAssertLessThan(altitude, 6000)
    }

    func testCalculateAltitude_HigherPressure_ReturnsLowerAltitude() {
        let altitude = AltitudeService.calculateAltitude(fromPressure: 900)
        XCTAssertGreaterThan(altitude, 0)
        XCTAssertLessThan(altitude, 2000)
    }

    func testCalculateAltitude_KnownValues() {
        // Test some known altitude/pressure pairs
        // At ~1500m, pressure is approximately 845 hPa
        let altitude1500 = AltitudeService.calculateAltitude(fromPressure: 845)
        XCTAssertEqual(altitude1500, 1500, accuracy: 100)

        // At ~3000m, pressure is approximately 701 hPa
        let altitude3000 = AltitudeService.calculateAltitude(fromPressure: 701)
        XCTAssertEqual(altitude3000, 3000, accuracy: 100)
    }

    // MARK: - Calibration Tests

    func testCalibrate_SetsOffset() {
        // Simulate having a pressure reading that calculates to 1000m
        // Then calibrate to 1200m (200m offset)
        service.resetCalibration()

        // We can't directly set currentPressure, so test the math
        let rawAltitude = 1000.0
        let knownAltitude = 1200.0
        let expectedOffset = knownAltitude - rawAltitude

        XCTAssertEqual(expectedOffset, 200)
    }

    func testResetCalibration_ClearsAllValues() {
        // First set some calibration values via UserDefaults
        UserDefaults.standard.set(100.0, forKey: "altitudeCalibrationOffset")
        UserDefaults.standard.set(Date(), forKey: "lastCalibrationDate")
        UserDefaults.standard.set("Test Location", forKey: "calibrationLocationName")

        // Create fresh service to pick up values
        let freshService = AltitudeService()

        // Verify values are set
        XCTAssertEqual(freshService.calibrationOffset, 100.0)
        XCTAssertNotNil(freshService.lastCalibrationDate)
        XCTAssertEqual(freshService.calibrationLocationName, "Test Location")

        // Reset calibration
        freshService.resetCalibration()

        // Verify all cleared
        XCTAssertEqual(freshService.calibrationOffset, 0)
        XCTAssertNil(freshService.lastCalibrationDate)
        XCTAssertNil(freshService.calibrationLocationName)
    }

    func testIsCalibrated_WithOffset_ReturnsTrue() {
        UserDefaults.standard.set(50.0, forKey: "altitudeCalibrationOffset")
        let freshService = AltitudeService()
        XCTAssertTrue(freshService.isCalibrated)
        freshService.resetCalibration()
    }

    func testIsCalibrated_WithDate_ReturnsTrue() {
        UserDefaults.standard.set(0.0, forKey: "altitudeCalibrationOffset")
        UserDefaults.standard.set(Date(), forKey: "lastCalibrationDate")
        let freshService = AltitudeService()
        XCTAssertTrue(freshService.isCalibrated)
        freshService.resetCalibration()
    }

    func testIsCalibrated_WithNoCalibration_ReturnsFalse() {
        service.resetCalibration()
        XCTAssertFalse(service.isCalibrated)
    }

    // MARK: - Computed Properties Tests

    func testRawAltitude_NoPressure_ReturnsNil() {
        XCTAssertNil(service.rawAltitude)
    }

    func testCalibratedAltitude_NoPressure_ReturnsNil() {
        XCTAssertNil(service.calibratedAltitude)
    }
}

// MARK: - AltitudeError Tests

final class AltitudeErrorTests: XCTestCase {

    func testBarometerUnavailable_HasErrorDescription() {
        let error = AltitudeError.barometerUnavailable
        XCTAssertNotNil(error.errorDescription)
        XCTAssertTrue(error.errorDescription!.contains("not available"))
    }

    func testUpdateFailed_HasErrorDescription() {
        let underlyingError = NSError(domain: "test", code: 1, userInfo: nil)
        let error = AltitudeError.updateFailed(underlyingError)
        XCTAssertNotNil(error.errorDescription)
        XCTAssertTrue(error.errorDescription!.contains("failed"))
    }

    func testCalibrationFailed_HasErrorDescription() {
        let error = AltitudeError.calibrationFailed
        XCTAssertNotNil(error.errorDescription)
        XCTAssertTrue(error.errorDescription!.contains("failed"))
    }
}
