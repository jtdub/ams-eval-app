import Foundation
import CoreMotion

/// Service class using CoreMotion CMAltimeter for barometric altitude
@Observable
final class AltitudeService: @unchecked Sendable {
    // MARK: - Published Properties

    /// Current barometric pressure in hectopascals (hPa)
    private(set) var currentPressure: Double?

    /// Relative altitude change since last reset (from CMAltimeter)
    private(set) var relativeAltitude: Double?

    /// Whether the altimeter is currently updating
    private(set) var isUpdating = false

    /// Whether barometer is available on this device
    private(set) var isBarometerAvailable: Bool

    /// Last error that occurred
    private(set) var lastError: Error?

    // MARK: - Calibration Properties

    /// Calibration offset in meters (added to calculated altitude)
    var calibrationOffset: Double {
        get { UserDefaults.standard.double(forKey: Keys.calibrationOffset) }
        set { UserDefaults.standard.set(newValue, forKey: Keys.calibrationOffset) }
    }

    /// Timestamp of last calibration
    var lastCalibrationDate: Date? {
        get { UserDefaults.standard.object(forKey: Keys.lastCalibrationDate) as? Date }
        set { UserDefaults.standard.set(newValue, forKey: Keys.lastCalibrationDate) }
    }

    /// Location name where last calibrated
    var calibrationLocationName: String? {
        get { UserDefaults.standard.string(forKey: Keys.calibrationLocationName) }
        set { UserDefaults.standard.set(newValue, forKey: Keys.calibrationLocationName) }
    }

    // MARK: - Computed Properties

    /// Calculated altitude from current pressure (without calibration)
    var rawAltitude: Double? {
        guard let pressure = currentPressure else { return nil }
        return Self.calculateAltitude(fromPressure: pressure)
    }

    /// Calibrated altitude from current pressure
    var calibratedAltitude: Double? {
        guard let raw = rawAltitude else { return nil }
        return raw + calibrationOffset
    }

    /// Whether calibration has been set
    var isCalibrated: Bool {
        calibrationOffset != 0 || lastCalibrationDate != nil
    }

    // MARK: - Private Properties

    private let altimeter: CMAltimeter
    private let operationQueue: OperationQueue

    // MARK: - Constants

    private enum Keys {
        static let calibrationOffset = "altitudeCalibrationOffset"
        static let lastCalibrationDate = "lastCalibrationDate"
        static let calibrationLocationName = "calibrationLocationName"
    }

    // MARK: - Initialization

    init() {
        self.altimeter = CMAltimeter()
        self.operationQueue = OperationQueue()
        operationQueue.name = "AltitudeServiceQueue"
        self.isBarometerAvailable = CMAltimeter.isRelativeAltitudeAvailable()
    }

    // MARK: - Public Methods

    /// Start receiving altitude updates
    func startUpdates() {
        guard isBarometerAvailable else {
            lastError = AltitudeError.barometerUnavailable
            return
        }

        guard !isUpdating else { return }

        isUpdating = true
        lastError = nil

        altimeter.startRelativeAltitudeUpdates(to: operationQueue) { [weak self] data, error in
            Task { @MainActor [weak self] in
                guard let self = self else { return }

                if let error = error {
                    self.lastError = AltitudeError.updateFailed(error)
                    return
                }

                guard let data = data else { return }

                // Pressure is in kilopascals, convert to hectopascals
                self.currentPressure = data.pressure.doubleValue * 10.0
                self.relativeAltitude = data.relativeAltitude.doubleValue
            }
        }
    }

    /// Stop receiving altitude updates
    func stopUpdates() {
        altimeter.stopRelativeAltitudeUpdates()
        isUpdating = false
    }

    /// Calibrate the altimeter to a known altitude
    /// - Parameters:
    ///   - knownAltitude: The known altitude at the current location in meters
    ///   - locationName: Optional name of the calibration location
    func calibrate(toKnownAltitude knownAltitude: Double, locationName: String? = nil) {
        guard let rawAltitude = rawAltitude else { return }

        calibrationOffset = knownAltitude - rawAltitude
        lastCalibrationDate = Date()
        calibrationLocationName = locationName
    }

    /// Reset calibration to default
    func resetCalibration() {
        calibrationOffset = 0
        lastCalibrationDate = nil
        calibrationLocationName = nil
    }

    // MARK: - Static Methods

    /// Calculate altitude from barometric pressure using the barometric formula
    /// h = 44330 × (1 - (P/P₀)^0.1903)
    /// - Parameter pressure: Pressure in hectopascals (hPa)
    /// - Parameter seaLevelPressure: Sea level reference pressure (default 1013.25 hPa)
    /// - Returns: Altitude in meters
    static func calculateAltitude(
        fromPressure pressure: Double,
        seaLevelPressure: Double = LocationData.standardSeaLevelPressure
    ) -> Double {
        LocationData.calculateAltitude(fromPressure: pressure, seaLevelPressure: seaLevelPressure)
    }
}

// MARK: - AltitudeError

/// Errors that can occur when using altitude services
enum AltitudeError: LocalizedError {
    case barometerUnavailable
    case updateFailed(Error)
    case calibrationFailed

    var errorDescription: String? {
        switch self {
        case .barometerUnavailable:
            return "Barometer is not available on this device"
        case .updateFailed(let error):
            return "Altitude update failed: \(error.localizedDescription)"
        case .calibrationFailed:
            return "Calibration failed"
        }
    }
}
