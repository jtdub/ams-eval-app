import SwiftUI

/// Centralized color system for the app with dark mode support
enum AppColors {

    // MARK: - Severity Colors

    /// Colors for AMS severity levels
    enum Severity {
        /// Background color for severity badge/card
        static func background(for severity: AMSSeverity) -> Color {
            switch severity {
            case .none: return Color("severityNoneBackground", bundle: nil)
            case .mild: return Color("severityMildBackground", bundle: nil)
            case .moderate: return Color("severityModerateBackground", bundle: nil)
            case .severe: return Color("severitySevereBackground", bundle: nil)
            }
        }

        /// Foreground/text color for severity badge
        static func foreground(for severity: AMSSeverity) -> Color {
            switch severity {
            case .none, .severe:
                return .white
            case .mild, .moderate:
                return .black
            }
        }

        /// Subtle background for cards showing severity
        static func cardBackground(for severity: AMSSeverity) -> Color {
            switch severity {
            case .none: return Color.green.opacity(0.15)
            case .mild: return Color.yellow.opacity(0.15)
            case .moderate: return Color.orange.opacity(0.15)
            case .severe: return Color.red.opacity(0.15)
            }
        }

        /// Semantic colors that adapt to light/dark mode
        static var none: Color { .green }
        static var mild: Color { .yellow }
        static var moderate: Color { .orange }
        static var severe: Color { .red }
    }

    // MARK: - Sync Status Colors

    /// Colors for iCloud sync status indicators
    enum SyncStatus {
        static var synced: Color { .green }
        static var syncing: Color { .blue }
        static var offline: Color { .gray }
        static var error: Color { .red }
    }

    // MARK: - Score Colors

    /// Color for individual symptom scores (0-3)
    static func scoreColor(for score: Int) -> Color {
        switch score {
        case 0: return .green
        case 1: return .yellow
        case 2: return .orange
        case 3: return .red
        default: return .primary
        }
    }

    /// Color for total Lake Louise Score (0-12)
    static func totalScoreColor(for score: Int, hasAMS: Bool) -> Color {
        guard hasAMS else { return .green }

        switch score {
        case 3...5: return Severity.mild
        case 6...9: return Severity.moderate
        case 10...12: return Severity.severe
        default: return .green
        }
    }

    // MARK: - Vitals Colors

    /// Color for SpO2 values
    static func spo2Color(for value: Int) -> Color {
        switch value {
        case 95...100: return .green
        case 90..<95: return .yellow
        case 85..<90: return .orange
        default: return .red
        }
    }
}
