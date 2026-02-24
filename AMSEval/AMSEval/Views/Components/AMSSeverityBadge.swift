import SwiftUI

/// Badge displaying AMS severity with appropriate color and icon
@MainActor
struct AMSSeverityBadge: View {
    let severity: AMSSeverity

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// Whether to show the icon alongside the text
    var showIcon: Bool = true

    /// Whether this is a compact display (icon only)
    var isCompact: Bool = false

    private var horizontalPadding: CGFloat {
        dynamicTypeSize.isAccessibilitySize ? 10 : 6
    }

    private var verticalPadding: CGFloat {
        dynamicTypeSize.isAccessibilitySize ? 4 : 2
    }

    var body: some View {
        HStack(spacing: 4) {
            if showIcon {
                Image(systemName: severity.iconName)
                    .font(isCompact ? .caption : .caption2)
            }

            if !isCompact {
                Text(severity.rawValue)
                    .font(.caption2)
                    .fontWeight(.semibold)
            }
        }
        .foregroundStyle(severity.foregroundColor)
        .padding(.horizontal, horizontalPadding)
        .padding(.vertical, verticalPadding)
        .background(severity.backgroundColor)
        .clipShape(Capsule())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(severity.accessibilityLabel)
        .accessibilityHint(severity.accessibilityDescription)
    }
}

#Preview("All Severities") {
    VStack(spacing: 16) {
        AMSSeverityBadge(severity: .none)
        AMSSeverityBadge(severity: .mild)
        AMSSeverityBadge(severity: .moderate)
        AMSSeverityBadge(severity: .severe)
    }
    .padding()
}

#Preview("Compact Mode") {
    VStack(spacing: 16) {
        AMSSeverityBadge(severity: .none, isCompact: true)
        AMSSeverityBadge(severity: .mild, isCompact: true)
        AMSSeverityBadge(severity: .moderate, isCompact: true)
        AMSSeverityBadge(severity: .severe, isCompact: true)
    }
    .padding()
}

#Preview("Accessibility Sizes") {
    VStack(spacing: 16) {
        AMSSeverityBadge(severity: .moderate)
            .environment(\.dynamicTypeSize, .large)

        AMSSeverityBadge(severity: .moderate)
            .environment(\.dynamicTypeSize, .accessibility3)
    }
    .padding()
}
