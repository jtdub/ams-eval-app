import Foundation

/// Vital signs recorded during an evaluation
struct Vitals: Codable, Equatable {
    /// Peripheral oxygen saturation (0-100%)
    var spo2: Int?

    /// Heart rate in beats per minute
    var heartRate: Int?

    init(spo2: Int? = nil, heartRate: Int? = nil) {
        // Validate SpO2 range
        if let spo2 = spo2 {
            self.spo2 = min(max(spo2, 0), 100)
        } else {
            self.spo2 = nil
        }

        // Validate heart rate range (reasonable bounds)
        if let heartRate = heartRate {
            self.heartRate = min(max(heartRate, 20), 300)
        } else {
            self.heartRate = nil
        }
    }

    /// Whether any vitals have been recorded
    var hasData: Bool {
        spo2 != nil || heartRate != nil
    }
}

// MARK: - SpO2 Altitude Guidelines

extension Vitals {
    /// Expected SpO2 ranges at various altitudes
    static let altitudeSpO2Ranges: [(altitude: Int, range: ClosedRange<Int>, description: String)] = [
        (0, 95...100, "Sea level"),
        (2000, 93...97, "2,000m (6,500ft)"),
        (2500, 92...96, "2,500m (8,200ft)"),
        (3000, 90...94, "3,000m (10,000ft)"),
        (3500, 88...92, "3,500m (11,500ft)"),
        (4000, 85...90, "4,000m (13,100ft)"),
        (4500, 80...88, "4,500m (14,800ft)"),
        (5000, 78...85, "5,000m (16,400ft)"),
        (5500, 75...85, "5,500m+ (18,000ft+)")
    ]

    /// Get expected SpO2 range for a given altitude
    static func expectedSpO2Range(forAltitude altitude: Double) -> ClosedRange<Int>? {
        let altitudeInt = Int(altitude)

        // Find the appropriate range (iterate from highest to lowest altitude)
        for entry in altitudeSpO2Ranges.reversed() {
            if altitudeInt >= entry.altitude {
                return entry.range
            }
        }

        return altitudeSpO2Ranges.first?.range
    }

    /// Check if SpO2 is concerning for the given altitude
    func isSpO2Concerning(atAltitude altitude: Double?) -> Bool {
        guard let spo2 = spo2 else { return false }

        if let altitude = altitude,
           let expectedRange = Vitals.expectedSpO2Range(forAltitude: altitude) {
            // Concerning if significantly below expected range
            return spo2 < expectedRange.lowerBound - 5
        }

        // Without altitude context, below 75% is always concerning
        return spo2 < 75
    }
}
