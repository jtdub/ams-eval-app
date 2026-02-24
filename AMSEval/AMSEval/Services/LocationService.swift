import Foundation
import CoreLocation

/// Service class wrapping CoreLocation for GPS functionality
@Observable
final class LocationService: NSObject, @unchecked Sendable {
    // MARK: - Published Properties

    /// Current location from GPS
    private(set) var currentLocation: CLLocation?

    /// Current authorization status
    private(set) var authorizationStatus: CLAuthorizationStatus = .notDetermined

    /// Whether location services are currently loading
    private(set) var isLoading = false

    /// Last error that occurred
    private(set) var lastError: Error?

    // MARK: - Computed Properties

    /// Whether the app is authorized to use location services
    var isAuthorized: Bool {
        authorizationStatus == .authorizedWhenInUse || authorizationStatus == .authorizedAlways
    }

    /// Whether location permission has been determined
    var isPermissionDetermined: Bool {
        authorizationStatus != .notDetermined
    }

    /// Whether location services are denied
    var isDenied: Bool {
        authorizationStatus == .denied || authorizationStatus == .restricted
    }

    /// Current GPS altitude in meters, if available
    var gpsAltitude: Double? {
        guard let location = currentLocation,
              location.verticalAccuracy >= 0 else {
            return nil
        }
        return location.altitude
    }

    /// Current latitude, if available
    var latitude: Double? {
        currentLocation?.coordinate.latitude
    }

    /// Current longitude, if available
    var longitude: Double? {
        currentLocation?.coordinate.longitude
    }

    /// Horizontal accuracy of the current location
    var horizontalAccuracy: Double? {
        guard let location = currentLocation,
              location.horizontalAccuracy >= 0 else {
            return nil
        }
        return location.horizontalAccuracy
    }

    /// Vertical accuracy of the current altitude
    var verticalAccuracy: Double? {
        guard let location = currentLocation,
              location.verticalAccuracy >= 0 else {
            return nil
        }
        return location.verticalAccuracy
    }

    // MARK: - Private Properties

    private let locationManager: CLLocationManager
    private var locationContinuation: CheckedContinuation<CLLocation, Error>?

    /// Timeout duration for location requests in seconds
    private let locationTimeout: TimeInterval = 30

    // MARK: - Initialization

    override init() {
        self.locationManager = CLLocationManager()
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        authorizationStatus = locationManager.authorizationStatus
    }

    // MARK: - Public Methods

    /// Request location permission
    func requestPermission() {
        locationManager.requestWhenInUseAuthorization()
    }

    /// Get current location asynchronously with timeout
    func getCurrentLocation() async throws -> CLLocation {
        guard isAuthorized else {
            throw LocationError.notAuthorized
        }

        isLoading = true
        lastError = nil

        defer {
            isLoading = false
        }

        return try await withThrowingTaskGroup(of: CLLocation.self) { group in
            // Task 1: Request location
            group.addTask {
                try await withCheckedThrowingContinuation { continuation in
                    Task { @MainActor in
                        self.locationContinuation = continuation
                        self.locationManager.requestLocation()
                    }
                }
            }

            // Task 2: Timeout
            group.addTask {
                try await Task.sleep(for: .seconds(self.locationTimeout))
                throw LocationError.timeout
            }

            // Return first successful result or throw first error
            guard let result = try await group.next() else {
                throw LocationError.timeout
            }

            // Cancel remaining tasks
            group.cancelAll()

            return result
        }
    }

    /// Stop any ongoing location requests
    func stopUpdates() {
        locationManager.stopUpdatingLocation()
        locationContinuation = nil
        isLoading = false
    }
}

// MARK: - CLLocationManagerDelegate

extension LocationService: CLLocationManagerDelegate {
    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        Task { @MainActor in
            guard let location = locations.last else { return }
            self.currentLocation = location
            self.locationContinuation?.resume(returning: location)
            self.locationContinuation = nil
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        Task { @MainActor in
            self.lastError = error
            self.locationContinuation?.resume(throwing: LocationError.locationUnavailable(error))
            self.locationContinuation = nil
        }
    }

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        Task { @MainActor in
            self.authorizationStatus = manager.authorizationStatus
        }
    }
}

// MARK: - LocationError

/// Errors that can occur when using location services
enum LocationError: LocalizedError {
    case notAuthorized
    case locationUnavailable(Error)
    case timeout

    var errorDescription: String? {
        switch self {
        case .notAuthorized:
            return "Location access not authorized"
        case .locationUnavailable(let error):
            return "Location unavailable: \(error.localizedDescription)"
        case .timeout:
            return "Location request timed out"
        }
    }
}
