import SwiftUI

/// Badge displaying AMS severity with appropriate color
struct AMSSeverityBadge: View {
    let severity: AMSSeverity

    var backgroundColor: Color {
        switch severity {
        case .none:
            return .green
        case .mild:
            return .yellow
        case .moderate:
            return .orange
        case .severe:
            return .red
        }
    }

    var foregroundColor: Color {
        switch severity {
        case .none, .severe:
            return .white
        case .mild, .moderate:
            return .black
        }
    }

    var body: some View {
        Text(severity.rawValue)
            .font(.caption2)
            .fontWeight(.semibold)
            .foregroundStyle(foregroundColor)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(backgroundColor)
            .clipShape(Capsule())
    }
}

#Preview {
    VStack(spacing: 16) {
        AMSSeverityBadge(severity: .none)
        AMSSeverityBadge(severity: .mild)
        AMSSeverityBadge(severity: .moderate)
        AMSSeverityBadge(severity: .severe)
    }
    .padding()
}
