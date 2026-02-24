import XCTest
import CoreLocation
@testable import AMSEval

@MainActor
final class LocationServiceTests: XCTestCase {

    // MARK: - Initialization Tests

    func testInit_DefaultValues() {
        let service = LocationService()
        XCTAssertNil(service.currentLocation)
        XCTAssertFalse(service.isLoading)
        XCTAssertNil(service.lastError)
    }

    // MARK: - Computed Properties Tests

    func testIsAuthorized_ReturnsConsistentValue() {
        // Note: Authorization state depends on simulator/device settings
        // We can only verify the property returns a consistent boolean value
        let service = LocationService()
        let status = CLLocationManager().authorizationStatus
        let expectedAuthorized = (status == .authorizedWhenInUse || status == .authorizedAlways)
        XCTAssertEqual(service.isAuthorized, expectedAuthorized)
    }

    func testIsPermissionDetermined_ReturnsConsistentValue() {
        // Note: Permission state depends on simulator/device settings
        // We can only verify the property returns a consistent boolean value
        let service = LocationService()
        let status = CLLocationManager().authorizationStatus
        let expectedDetermined = (status != .notDetermined)
        XCTAssertEqual(service.isPermissionDetermined, expectedDetermined)
    }

    func testGpsAltitude_NoLocation_ReturnsNil() {
        let service = LocationService()
        XCTAssertNil(service.gpsAltitude)
    }

    func testLatitude_NoLocation_ReturnsNil() {
        let service = LocationService()
        XCTAssertNil(service.latitude)
    }

    func testLongitude_NoLocation_ReturnsNil() {
        let service = LocationService()
        XCTAssertNil(service.longitude)
    }

    func testHorizontalAccuracy_NoLocation_ReturnsNil() {
        let service = LocationService()
        XCTAssertNil(service.horizontalAccuracy)
    }

    func testVerticalAccuracy_NoLocation_ReturnsNil() {
        let service = LocationService()
        XCTAssertNil(service.verticalAccuracy)
    }
}

// MARK: - LocationError Tests

final class LocationErrorTests: XCTestCase {

    func testNotAuthorized_HasErrorDescription() {
        let error = LocationError.notAuthorized
        XCTAssertNotNil(error.errorDescription)
        XCTAssertTrue(error.errorDescription!.contains("not authorized"))
    }

    func testLocationUnavailable_HasErrorDescription() {
        let underlyingError = NSError(domain: "test", code: 1, userInfo: nil)
        let error = LocationError.locationUnavailable(underlyingError)
        XCTAssertNotNil(error.errorDescription)
        XCTAssertTrue(error.errorDescription!.contains("unavailable"))
    }

    func testTimeout_HasErrorDescription() {
        let error = LocationError.timeout
        XCTAssertNotNil(error.errorDescription)
        XCTAssertTrue(error.errorDescription!.contains("timed out"))
    }
}
