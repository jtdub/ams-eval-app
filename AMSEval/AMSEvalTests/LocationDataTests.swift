import XCTest
@testable import AMSEval

final class LocationDataTests: XCTestCase {

    // MARK: - Initialization Tests

    func testInit_DefaultValues_AllNil() {
        let location = LocationData()
        XCTAssertNil(location.latitude)
        XCTAssertNil(location.longitude)
        XCTAssertNil(location.altitude)
        XCTAssertNil(location.altitudeSource)
        XCTAssertNil(location.barometricPressure)
        XCTAssertNil(location.locationName)
    }

    func testInit_WithAltitude_SetsCorrectly() {
        let location = LocationData(altitude: 4500, altitudeSource: .gps)
        XCTAssertEqual(location.altitude, 4500)
        XCTAssertEqual(location.altitudeSource, .gps)
    }

    func testInit_WithCoordinates_SetsCorrectly() {
        let location = LocationData(latitude: 27.9881, longitude: 86.9250)
        XCTAssertEqual(location.latitude, 27.9881)
        XCTAssertEqual(location.longitude, 86.9250)
    }

    // MARK: - HasData Tests

    func testHasData_NoData_ReturnsFalse() {
        let location = LocationData()
        XCTAssertFalse(location.hasData)
    }

    func testHasData_WithAltitude_ReturnsTrue() {
        let location = LocationData(altitude: 3500)
        XCTAssertTrue(location.hasData)
    }

    func testHasData_WithCoordinates_ReturnsTrue() {
        let location = LocationData(latitude: 27.9881, longitude: 86.9250)
        XCTAssertTrue(location.hasData)
    }

    func testHasData_WithLocationName_ReturnsTrue() {
        let location = LocationData(locationName: "Base Camp")
        XCTAssertTrue(location.hasData)
    }

    // MARK: - Formatted Altitude Tests

    func testFormattedAltitude_WithAltitude_ReturnsFormattedString() {
        let location = LocationData(altitude: 4500)
        XCTAssertNotNil(location.formattedAltitude)
        XCTAssertTrue(location.formattedAltitude!.contains("4,500") || location.formattedAltitude!.contains("4500"))
        XCTAssertTrue(location.formattedAltitude!.contains("m"))
    }

    func testFormattedAltitude_NoAltitude_ReturnsNil() {
        let location = LocationData()
        XCTAssertNil(location.formattedAltitude)
    }

    // MARK: - Formatted Coordinates Tests

    func testFormattedCoordinates_WithCoordinates_ReturnsFormattedString() {
        let location = LocationData(latitude: 27.9881, longitude: 86.9250)
        XCTAssertNotNil(location.formattedCoordinates)
    }

    func testFormattedCoordinates_NoCoordinates_ReturnsNil() {
        let location = LocationData()
        XCTAssertNil(location.formattedCoordinates)
    }

    func testFormattedCoordinates_PartialCoordinates_ReturnsNil() {
        let location = LocationData(latitude: 27.9881)
        XCTAssertNil(location.formattedCoordinates)
    }

    // MARK: - Altitude Calculation Tests

    func testCalculateAltitudeFromPressure_StandardPressure_ReturnsSeaLevel() {
        let altitude = LocationData.calculateAltitude(fromPressure: 1013.25)
        XCTAssertEqual(altitude, 0, accuracy: 1)
    }

    func testCalculateAltitudeFromPressure_LowerPressure_ReturnsHigherAltitude() {
        // ~500 hPa is approximately 5500m
        let altitude = LocationData.calculateAltitude(fromPressure: 500)
        XCTAssertGreaterThan(altitude, 5000)
        XCTAssertLessThan(altitude, 6000)
    }

    func testCalculateAltitudeFromPressure_HigherPressure_ReturnsLowerAltitude() {
        let altitude = LocationData.calculateAltitude(fromPressure: 900)
        XCTAssertGreaterThan(altitude, 0)
        XCTAssertLessThan(altitude, 2000)
    }

    // MARK: - Altitude Source Tests

    func testAltitudeSource_GPS_HasCorrectRawValue() {
        XCTAssertEqual(AltitudeSource.gps.rawValue, "GPS")
    }

    func testAltitudeSource_Barometric_HasCorrectRawValue() {
        XCTAssertEqual(AltitudeSource.barometric.rawValue, "Barometric")
    }

    func testAltitudeSource_Hybrid_HasCorrectRawValue() {
        XCTAssertEqual(AltitudeSource.hybrid.rawValue, "Hybrid")
    }

    func testAltitudeSource_Manual_HasCorrectRawValue() {
        XCTAssertEqual(AltitudeSource.manual.rawValue, "Manual")
    }

    // MARK: - Codable Tests

    func testCodable_EncodesAndDecodesCorrectly() throws {
        let original = LocationData(
            altitude: 5364,
            altitudeSource: .hybrid,
            barometricPressure: 500,
            latitude: 27.9881,
            longitude: 86.9250,
            locationName: "Everest Base Camp"
        )
        let encoder = JSONEncoder()
        let decoder = JSONDecoder()

        let data = try encoder.encode(original)
        let decoded = try decoder.decode(LocationData.self, from: data)

        XCTAssertEqual(decoded.latitude, original.latitude)
        XCTAssertEqual(decoded.longitude, original.longitude)
        XCTAssertEqual(decoded.altitude, original.altitude)
        XCTAssertEqual(decoded.altitudeSource, original.altitudeSource)
        XCTAssertEqual(decoded.barometricPressure, original.barometricPressure)
        XCTAssertEqual(decoded.locationName, original.locationName)
    }
}
