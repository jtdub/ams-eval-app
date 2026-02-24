import Foundation

/// Source of altitude measurement
enum AltitudeSource: String, Codable, CaseIterable {
    case gps = "GPS"
    case barometric = "Barometric"
    case hybrid = "Hybrid"
    case manual = "Manual"

    var icon: String {
        switch self {
        case .gps: return "location.fill"
        case .barometric: return "barometer"
        case .hybrid: return "location.fill.viewfinder"
        case .manual: return "pencil"
        }
    }
}

/// Location and altitude data for an evaluation
struct LocationData: Codable, Equatable {
    /// Altitude in meters
    var altitude: Double?

    /// Source of the altitude measurement
    var altitudeSource: AltitudeSource?

    /// Barometric pressure in hectopascals (hPa)
    var barometricPressure: Double?

    /// Latitude coordinate
    var latitude: Double?

    /// Longitude coordinate
    var longitude: Double?

    /// User-provided location name (e.g., "Base Camp", "Camp 2")
    var locationName: String?

    init(
        altitude: Double? = nil,
        altitudeSource: AltitudeSource? = nil,
        barometricPressure: Double? = nil,
        latitude: Double? = nil,
        longitude: Double? = nil,
        locationName: String? = nil
    ) {
        self.altitude = altitude
        self.altitudeSource = altitudeSource
        self.barometricPressure = barometricPressure
        self.latitude = latitude
        self.longitude = longitude
        self.locationName = locationName
    }

    /// Whether any location data has been recorded
    var hasData: Bool {
        altitude != nil || latitude != nil || locationName != nil
    }

    /// Formatted altitude string
    var formattedAltitude: String? {
        guard let altitude = altitude else { return nil }
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 0
        if let formatted = formatter.string(from: NSNumber(value: altitude)) {
            return "\(formatted)m"
        }
        return "\(Int(altitude))m"
    }

    /// Formatted coordinates string
    var formattedCoordinates: String? {
        guard let latitude = latitude, let longitude = longitude else { return nil }
        let latDirection = latitude >= 0 ? "N" : "S"
        let lonDirection = longitude >= 0 ? "E" : "W"
        return String(format: "%.4f° %@, %.4f° %@",
                      abs(latitude), latDirection,
                      abs(longitude), lonDirection)
    }
}

// MARK: - Altitude Calculations

extension LocationData {
    /// Standard sea level pressure in hPa
    static let standardSeaLevelPressure: Double = 1013.25

    /// Calculate altitude from barometric pressure using the barometric formula
    /// h = 44330 × (1 - (P/P₀)^0.1903)
    static func calculateAltitude(fromPressure pressure: Double, seaLevelPressure: Double = standardSeaLevelPressure) -> Double {
        let ratio = pressure / seaLevelPressure
        let exponent = 0.1903
        return 44330.0 * (1.0 - pow(ratio, exponent))
    }

    /// Calculate expected pressure at a given altitude
    static func calculatePressure(atAltitude altitude: Double, seaLevelPressure: Double = standardSeaLevelPressure) -> Double {
        let ratio = 1.0 - (altitude / 44330.0)
        let exponent = 1.0 / 0.1903
        return seaLevelPressure * pow(ratio, exponent)
    }
}
