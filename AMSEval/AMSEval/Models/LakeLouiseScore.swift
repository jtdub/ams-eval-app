import Foundation
import SwiftUI

/// Severity level of Acute Mountain Sickness based on Lake Louise Score
enum AMSSeverity: String, Codable, CaseIterable {
    case none = "No AMS"
    case mild = "Mild AMS"
    case moderate = "Moderate AMS"
    case severe = "Severe AMS"

    var color: String {
        switch self {
        case .none: return "severityNone"
        case .mild: return "severityMild"
        case .moderate: return "severityModerate"
        case .severe: return "severitySevere"
        }
    }

    /// SF Symbol icon name for the severity level
    var iconName: String {
        switch self {
        case .none: return "checkmark.circle.fill"
        case .mild: return "exclamationmark.circle.fill"
        case .moderate: return "exclamationmark.triangle.fill"
        case .severe: return "xmark.octagon.fill"
        }
    }

    /// Background color for badges and cards
    var backgroundColor: Color {
        switch self {
        case .none: return .green
        case .mild: return .yellow
        case .moderate: return .orange
        case .severe: return .red
        }
    }

    /// Text/foreground color for badges
    var foregroundColor: Color {
        switch self {
        case .none, .severe:
            return .white
        case .mild, .moderate:
            return .black
        }
    }

    /// Accessibility description for VoiceOver
    var accessibilityDescription: String {
        switch self {
        case .none:
            return "No acute mountain sickness detected"
        case .mild:
            return "Mild acute mountain sickness. Do not ascend further. Rest at current altitude."
        case .moderate:
            return "Moderate acute mountain sickness. Consider descent. Monitor closely."
        case .severe:
            return "Severe acute mountain sickness. Immediate descent required. Medical emergency."
        }
    }

    /// Short accessibility label for badge
    var accessibilityLabel: String {
        rawValue
    }
}

/// Lake Louise Score for AMS assessment (2018 Consensus)
struct LakeLouiseScore: Codable, Equatable {
    /// Headache score (0-3). Required for AMS diagnosis.
    var headache: Int

    /// Gastrointestinal symptoms score (0-3)
    var gastrointestinal: Int

    /// Fatigue/weakness score (0-3)
    var fatigue: Int

    /// Dizziness/lightheadedness score (0-3)
    var dizziness: Int

    /// Total Lake Louise Score (0-12)
    var totalScore: Int {
        headache + gastrointestinal + fatigue + dizziness
    }

    /// Whether AMS criteria are met (headache >= 1 AND total >= 3)
    var hasAMS: Bool {
        headache >= 1 && totalScore >= 3
    }

    /// AMS severity classification
    var severity: AMSSeverity {
        guard hasAMS else { return .none }

        switch totalScore {
        case 3...5: return .mild
        case 6...9: return .moderate
        case 10...12: return .severe
        default: return .none
        }
    }

    init(headache: Int = 0, gastrointestinal: Int = 0, fatigue: Int = 0, dizziness: Int = 0) {
        self.headache = min(max(headache, 0), 3)
        self.gastrointestinal = min(max(gastrointestinal, 0), 3)
        self.fatigue = min(max(fatigue, 0), 3)
        self.dizziness = min(max(dizziness, 0), 3)
    }
}

// MARK: - Score Descriptions

extension LakeLouiseScore {
    static let headacheDescriptions = [
        0: "No headache",
        1: "Mild headache",
        2: "Moderate headache",
        3: "Severe headache, incapacitating"
    ]

    static let gastrointestinalDescriptions = [
        0: "No GI symptoms",
        1: "Poor appetite or mild nausea",
        2: "Moderate nausea or vomiting",
        3: "Severe nausea and vomiting, incapacitating"
    ]

    static let fatigueDescriptions = [
        0: "Not tired or weak",
        1: "Mild fatigue/weakness",
        2: "Moderate fatigue/weakness",
        3: "Severe fatigue/weakness, incapacitating"
    ]

    static let dizzinessDescriptions = [
        0: "No dizziness",
        1: "Mild dizziness",
        2: "Moderate dizziness",
        3: "Severe dizziness, incapacitating"
    ]
}
