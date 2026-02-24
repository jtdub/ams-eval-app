import SwiftUI

// MARK: - Accessibility View Modifiers

/// View modifier for severity-related accessibility
struct SeverityAccessibilityModifier: ViewModifier {
    let severity: AMSSeverity
    let score: Int

    func body(content: Content) -> some View {
        content
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(accessibilityLabel)
            .accessibilityHint(accessibilityHint)
    }

    private var accessibilityLabel: String {
        "\(severity.rawValue), Lake Louise Score \(score) out of 12"
    }

    private var accessibilityHint: String {
        switch severity {
        case .none:
            return "No acute mountain sickness detected"
        case .mild:
            return "Mild symptoms. Do not ascend further, rest at current altitude"
        case .moderate:
            return "Moderate symptoms. Consider descent"
        case .severe:
            return "Severe symptoms. Immediate descent required"
        }
    }
}

extension View {
    /// Adds accessibility support for severity displays
    func severityAccessibility(_ severity: AMSSeverity, score: Int) -> some View {
        modifier(SeverityAccessibilityModifier(severity: severity, score: score))
    }
}

// MARK: - Common Accessibility Patterns

/// View modifier for row accessibility with combined label
struct AccessibleRowModifier: ViewModifier {
    let label: String
    let hint: String?

    init(label: String, hint: String? = nil) {
        self.label = label
        self.hint = hint
    }

    func body(content: Content) -> some View {
        content
            .accessibilityElement(children: .combine)
            .accessibilityLabel(label)
            .accessibilityHint(hint ?? "")
    }
}

extension View {
    /// Makes a row accessible with a combined label
    func accessibleRow(label: String, hint: String? = nil) -> some View {
        modifier(AccessibleRowModifier(label: label, hint: hint))
    }
}

// MARK: - Dynamic Type Support

/// View modifier that adjusts padding based on Dynamic Type size
struct DynamicTypePaddingModifier: ViewModifier {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    let horizontal: CGFloat
    let vertical: CGFloat

    func body(content: Content) -> some View {
        let scale = dynamicTypeSize.isAccessibilitySize ? 1.5 : 1.0
        return content
            .padding(.horizontal, horizontal * scale)
            .padding(.vertical, vertical * scale)
    }
}

extension View {
    /// Applies padding that scales with Dynamic Type for accessibility sizes
    func dynamicTypePadding(horizontal: CGFloat = 0, vertical: CGFloat = 0) -> some View {
        modifier(DynamicTypePaddingModifier(horizontal: horizontal, vertical: vertical))
    }
}

// MARK: - Accessibility Announcements

extension View {
    /// Announces a value change to VoiceOver
    func announceValueChange(_ value: String) -> some View {
        self.accessibilityValue(value)
    }
}

// MARK: - Score Accessibility

/// Generates accessibility description for a symptom score
func scoreAccessibilityDescription(symptom: String, score: Int, description: String?) -> String {
    var result = "\(symptom): \(score) out of 3"
    if let desc = description {
        result += ", \(desc)"
    }
    return result
}

/// Generates accessibility description for vitals
func vitalsAccessibilityDescription(spo2: Int?, heartRate: Int?) -> String {
    var parts: [String] = []

    if let spo2 = spo2 {
        parts.append("Oxygen saturation \(spo2) percent")
    }

    if let hr = heartRate {
        parts.append("Heart rate \(hr) beats per minute")
    }

    return parts.isEmpty ? "No vitals recorded" : parts.joined(separator: ", ")
}

/// Generates accessibility description for location/altitude
func locationAccessibilityDescription(altitude: String?, locationName: String?) -> String {
    var parts: [String] = []

    if let altitude = altitude {
        parts.append("Altitude \(altitude)")
    }

    if let name = locationName, !name.isEmpty {
        parts.append("at \(name)")
    }

    return parts.isEmpty ? "No location data" : parts.joined(separator: " ")
}
