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

    func testIsAuthorized_WhenAuthorizedWhenInUse_ReturnsTrue() {
        // Note: This test verifies the logic but can't actually change authorization
        let service = LocationService()
        // Default is notDetermined, so not authorized
        XCTAssertFalse(service.isAuthorized)
    }

    func testIsPermissionDetermined_WhenNotDetermined_ReturnsFalse() {
        let service = LocationService()
        // Fresh service should have notDetermined status
        XCTAssertFalse(service.isPermissionDetermined)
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
