import Foundation
import SwiftData

/// A single AMS evaluation record
@Model
final class Evaluation {
    /// Unique identifier
    var id: UUID = UUID()

    /// The person being evaluated
    var person: Person?

    /// Date and time of the evaluation
    var timestamp: Date = Date()

    /// Location and altitude data
    var location: LocationData?

    /// Vital signs (SpO2, heart rate)
    var vitals: Vitals = Vitals()

    /// Lake Louise Score assessment
    var lakeLouiseScore: LakeLouiseScore = LakeLouiseScore()

    /// Optional notes about the evaluation
    var notes: String?

    /// Date of last modification
    var modifiedAt: Date = Date()

    init(
        id: UUID = UUID(),
        person: Person? = nil,
        timestamp: Date = Date(),
        location: LocationData? = nil,
        vitals: Vitals = Vitals(),
        lakeLouiseScore: LakeLouiseScore = LakeLouiseScore(),
        notes: String? = nil,
        modifiedAt: Date = Date()
    ) {
        self.id = id
        self.person = person
        self.timestamp = timestamp
        self.location = location
        self.vitals = vitals
        self.lakeLouiseScore = lakeLouiseScore
        self.notes = notes
        self.modifiedAt = modifiedAt
    }
}

// MARK: - Computed Properties

extension Evaluation {
    /// Total Lake Louise Score
    var totalScore: Int {
        lakeLouiseScore.totalScore
    }

    /// AMS severity classification
    var severity: AMSSeverity {
        lakeLouiseScore.severity
    }

    /// Whether AMS criteria are met
    var hasAMS: Bool {
        lakeLouiseScore.hasAMS
    }

    /// Formatted timestamp
    var formattedTimestamp: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: timestamp)
    }

    /// Short formatted date
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d, yyyy"
        return formatter.string(from: timestamp)
    }

    /// Formatted time only
    var formattedTime: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: timestamp)
    }
}

// MARK: - Recommendations

extension Evaluation {
    /// Get action recommendations based on severity
    var recommendations: [String] {
        switch severity {
        case .none:
            return [
                "Continue normal activities",
                "Stay well hydrated (3-4L/day)",
                "Monitor for any symptom changes",
                "Reassess if symptoms develop"
            ]

        case .mild:
            return [
                "Do not ascend further",
                "Rest at current altitude",
                "Hydrate well (3-4L/day)",
                "Use mild analgesics for headache if needed",
                "Reassess every 4-6 hours",
                "Can continue if symptoms resolve"
            ]

        case .moderate:
            return [
                "Stop all ascent immediately",
                "Consider descent (300-1000m)",
                "Rest is mandatory",
                "Use supplemental oxygen if available",
                "Consider acetazolamide",
                "Descend if no improvement in 24 hours",
                "Do not sleep at higher altitude"
            ]

        case .severe:
            return [
                "IMMEDIATE DESCENT REQUIRED",
                "Descend minimum 500-1000m",
                "Use supplemental oxygen if available (2-4 L/min)",
                "Use portable hyperbaric chamber if available",
                "Consider dexamethasone",
                "Arrange medical evacuation if descent impossible",
                "This is a medical emergency"
            ]
        }
    }
}
