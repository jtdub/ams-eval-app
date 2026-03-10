import Foundation

// MARK: - Unit Conversions

enum UnitConversion {
    static let metersToFeet: Double = 3.28084
    static let feetToMeters: Double = 0.3048
}

// MARK: - Barometric Formula Constants

enum BarometricConstants {
    /// Standard sea level pressure in hectopascals (hPa)
    static let standardSeaLevelPressure: Double = 1013.25

    /// Coefficient used in the barometric altitude formula: h = coefficient * (1 - (P/P0)^exponent)
    static let altitudeCoefficient: Double = 44330.0

    /// Exponent used in the barometric altitude formula
    static let pressureExponent: Double = 0.1903
}

// MARK: - Timeouts

enum Timeouts {
    /// Timeout duration for location requests in seconds
    static let locationRequest: TimeInterval = 30
}
