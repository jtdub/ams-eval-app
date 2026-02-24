import Foundation
import CoreLocation

/// Manager that combines GPS and barometric altitude for hybrid detection
@Observable
final class AltitudeManager: @unchecked Sendable {
    // MARK: - Services

    let locationService: LocationService
    let altitudeService: AltitudeService

    // MARK: - Published Properties

    /// Current best altitude estimate
    private(set) var currentAltitude: Double?

    /// Source of the current altitude
    private(set) var altitudeSource: AltitudeSource?

    /// Whether altitude detection is in progress
    private(set) var isDetecting = false

    /// GPS altitude baseline for hybrid mode
    private var gpsBaseline: Double?

    /// Barometric altitude at GPS baseline capture
    private var baroBaseline: Double?

    // MARK: - Computed Properties

    /// Whether any altitude data is available
    var hasAltitude: Bool {
        currentAltitude != nil
    }

    /// Current location data packaged for saving
    var currentLocationData: LocationData {
        LocationData(
            altitude: currentAltitude,
            altitudeSource: altitudeSource,
            barometricPressure: altitudeService.currentPressure,
            latitude: locationService.latitude,
            longitude: locationService.longitude
        )
    }

    /// Formatted altitude string
    var formattedAltitude: String? {
        guard let altitude = currentAltitude else { return nil }
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 0
        if let formatted = formatter.string(from: NSNumber(value: altitude)) {
            return "\(formatted) m"
        }
        return "\(Int(altitude)) m"
    }

    /// Formatted coordinates string
    var formattedCoordinates: String? {
        guard let lat = locationService.latitude,
              let lon = locationService.longitude else {
            return nil
        }
        let latDirection = lat >= 0 ? "N" : "S"
        let lonDirection = lon >= 0 ? "E" : "W"
        return String(format: "%.4f° %@, %.4f° %@",
                      abs(lat), latDirection,
                      abs(lon), lonDirection)
    }

    /// Formatted pressure string
    var formattedPressure: String? {
        guard let pressure = altitudeService.currentPressure else { return nil }
        return String(format: "%.1f hPa", pressure)
    }

    // MARK: - Initialization

    init(locationService: LocationService = LocationService(),
         altitudeService: AltitudeService = AltitudeService()) {
        self.locationService = locationService
        self.altitudeService = altitudeService
    }

    // MARK: - Public Methods

    /// Request all necessary permissions
    func requestPermissions() {
        locationService.requestPermission()
    }

    /// Start altitude detection with best available method
    func startDetection() async {
        isDetecting = true

        // Start barometric updates if available
        if altitudeService.isBarometerAvailable {
            altitudeService.startUpdates()
        }

        // Try to get GPS location
        if locationService.isAuthorized {
            do {
                let location = try await locationService.getCurrentLocation()
                processLocation(location)
            } catch {
                // GPS failed, fall back to barometric only
                updateWithBarometricOnly()
            }
        } else if !locationService.isPermissionDetermined {
            // Permission not determined yet, wait for user response
            locationService.requestPermission()
        } else {
            // Location denied, use barometric only
            updateWithBarometricOnly()
        }

        isDetecting = false
    }

    /// Stop altitude detection
    func stopDetection() {
        altitudeService.stopUpdates()
        locationService.stopUpdates()
        isDetecting = false
    }

    /// Set altitude manually
    func setManualAltitude(_ altitude: Double) {
        currentAltitude = altitude
        altitudeSource = .manual
        gpsBaseline = nil
        baroBaseline = nil
    }

    /// Get best altitude estimate with source
    func getBestAltitude() -> (altitude: Double, source: AltitudeSource)? {
        guard let altitude = currentAltitude, let source = altitudeSource else {
            return nil
        }
        return (altitude, source)
    }

    /// Refresh altitude detection
    func refresh() async {
        stopDetection()
        currentAltitude = nil
        altitudeSource = nil
        gpsBaseline = nil
        baroBaseline = nil
        await startDetection()
    }

    // MARK: - Private Methods

    private func processLocation(_ location: CLLocation) {
        guard location.verticalAccuracy >= 0 else {
            updateWithBarometricOnly()
            return
        }

        let gpsAltitude = location.altitude

        // Check if we can do hybrid mode
        if altitudeService.isBarometerAvailable,
           let baroAltitude = altitudeService.calibratedAltitude {
            // Set baselines for hybrid mode
            gpsBaseline = gpsAltitude
            baroBaseline = baroAltitude
            currentAltitude = gpsAltitude
            altitudeSource = .hybrid
            startHybridTracking()
        } else {
            // GPS only mode
            currentAltitude = gpsAltitude
            altitudeSource = .gps
        }
    }

    private func updateWithBarometricOnly() {
        if let baroAltitude = altitudeService.calibratedAltitude {
            currentAltitude = baroAltitude
            altitudeSource = .barometric
        }
    }

    private func startHybridTracking() {
        // In hybrid mode, we use GPS as baseline and track relative changes
        // via barometer for more precise altitude changes
        guard let gpsBase = gpsBaseline,
              let baroBase = baroBaseline else {
            return
        }

        // Update altitude based on barometric change from baseline
        if let currentBaro = altitudeService.calibratedAltitude {
            let baroDelta = currentBaro - baroBase
            currentAltitude = gpsBase + baroDelta
        }
    }
}
