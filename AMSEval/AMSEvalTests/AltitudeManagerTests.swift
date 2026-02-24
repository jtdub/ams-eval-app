import XCTest
@testable import AMSEval

@MainActor
final class AltitudeManagerTests: XCTestCase {

    var manager: AltitudeManager!

    override func setUp() {
        super.setUp()
        manager = AltitudeManager()
    }

    override func tearDown() {
        manager.stopDetection()
        manager = nil
        super.tearDown()
    }

    // MARK: - Initialization Tests

    func testInit_DefaultValues() {
        XCTAssertNil(manager.currentAltitude)
        XCTAssertNil(manager.altitudeSource)
        XCTAssertFalse(manager.isDetecting)
    }

    func testInit_HasServices() {
        XCTAssertNotNil(manager.locationService)
        XCTAssertNotNil(manager.altitudeService)
    }

    // MARK: - Computed Properties Tests

    func testHasAltitude_NoAltitude_ReturnsFalse() {
        XCTAssertFalse(manager.hasAltitude)
    }

    func testFormattedAltitude_NoAltitude_ReturnsNil() {
        XCTAssertNil(manager.formattedAltitude)
    }

    func testFormattedCoordinates_NoLocation_ReturnsNil() {
        XCTAssertNil(manager.formattedCoordinates)
    }

    func testFormattedPressure_NoPressure_ReturnsNil() {
        XCTAssertNil(manager.formattedPressure)
    }

    func testCurrentLocationData_NoData_ReturnsEmptyLocationData() {
        let locationData = manager.currentLocationData
        XCTAssertNil(locationData.altitude)
        XCTAssertNil(locationData.altitudeSource)
        XCTAssertNil(locationData.latitude)
        XCTAssertNil(locationData.longitude)
    }

    // MARK: - Manual Altitude Tests

    func testSetManualAltitude_SetsAltitudeAndSource() {
        manager.setManualAltitude(4500)

        XCTAssertEqual(manager.currentAltitude, 4500)
        XCTAssertEqual(manager.altitudeSource, .manual)
        XCTAssertTrue(manager.hasAltitude)
    }

    func testSetManualAltitude_FormatsCorrectly() {
        manager.setManualAltitude(4500)

        XCTAssertNotNil(manager.formattedAltitude)
        XCTAssertTrue(manager.formattedAltitude!.contains("4") && manager.formattedAltitude!.contains("500"))
    }

    func testGetBestAltitude_WithManualAltitude_ReturnsValue() {
        manager.setManualAltitude(3000)

        let result = manager.getBestAltitude()
        XCTAssertNotNil(result)
        XCTAssertEqual(result?.altitude, 3000)
        XCTAssertEqual(result?.source, .manual)
    }

    func testGetBestAltitude_NoAltitude_ReturnsNil() {
        let result = manager.getBestAltitude()
        XCTAssertNil(result)
    }

    // MARK: - Location Data Tests

    func testCurrentLocationData_WithManualAltitude_IncludesAltitude() {
        manager.setManualAltitude(5000)

        let locationData = manager.currentLocationData
        XCTAssertEqual(locationData.altitude, 5000)
        XCTAssertEqual(locationData.altitudeSource, .manual)
    }

    // MARK: - Stop Detection Tests

    func testStopDetection_StopsUpdates() {
        manager.stopDetection()
        XCTAssertFalse(manager.isDetecting)
    }
}
