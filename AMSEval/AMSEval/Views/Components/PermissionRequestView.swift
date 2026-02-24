import SwiftUI
import CoreLocation

/// A view that explains and requests a specific permission
struct PermissionRequestView: View {
    let permissionType: PermissionType
    let onRequestPermission: () -> Void
    let onSkip: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            // Icon
            Image(systemName: permissionType.icon)
                .font(.system(size: 60))
                .foregroundStyle(permissionType.color)

            // Title and description
            VStack(spacing: 12) {
                Text(permissionType.title)
                    .font(.title2.bold())
                    .multilineTextAlignment(.center)

                Text(permissionType.description)
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }

            // Benefits list
            VStack(alignment: .leading, spacing: 12) {
                ForEach(permissionType.benefits, id: \.self) { benefit in
                    HStack(spacing: 12) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                        Text(benefit)
                            .font(.subheadline)
                    }
                }
            }
            .padding()
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            Spacer()

            // Buttons
            VStack(spacing: 12) {
                Button {
                    onRequestPermission()
                } label: {
                    Text(permissionType.buttonTitle)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)

                Button {
                    onSkip()
                } label: {
                    Text("Continue Without")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .controlSize(.large)
            }
            .padding(.bottom)
        }
        .padding()
    }
}

// MARK: - Permission Type

enum PermissionType {
    case location
    case motion

    var icon: String {
        switch self {
        case .location: return "location.fill"
        case .motion: return "barometer"
        }
    }

    var color: Color {
        switch self {
        case .location: return .blue
        case .motion: return .orange
        }
    }

    var title: String {
        switch self {
        case .location: return "Location Access"
        case .motion: return "Motion & Fitness"
        }
    }

    var description: String {
        switch self {
        case .location:
            return "AMS Eval uses your location to record GPS coordinates and altitude with your evaluations."
        case .motion:
            return "AMS Eval uses motion sensors to read barometric pressure for accurate altitude measurement."
        }
    }

    var benefits: [String] {
        switch self {
        case .location:
            return [
                "Record GPS altitude with evaluations",
                "Save coordinates for reference",
                "Track altitude changes over time"
            ]
        case .motion:
            return [
                "More precise altitude readings",
                "Track relative altitude changes",
                "Works without cell service"
            ]
        }
    }

    var buttonTitle: String {
        switch self {
        case .location: return "Allow Location Access"
        case .motion: return "Allow Motion Access"
        }
    }
}

// MARK: - Permission Denied View

/// View shown when permission has been denied
struct PermissionDeniedView: View {
    let permissionType: PermissionType
    let onOpenSettings: () -> Void
    let onContinue: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 60))
                .foregroundStyle(.orange)

            VStack(spacing: 12) {
                Text("\(permissionType.title) Denied")
                    .font(.title2.bold())

                Text("You can still use the app, but some features will be limited. You can enable access anytime in Settings.")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }

            Spacer()

            VStack(spacing: 12) {
                Button {
                    onOpenSettings()
                } label: {
                    Label("Open Settings", systemImage: "gear")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)

                Button {
                    onContinue()
                } label: {
                    Text("Continue Anyway")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .controlSize(.large)
            }
            .padding(.bottom)
        }
        .padding()
    }
}

// MARK: - Helper Functions

/// Open the app's settings page
@MainActor
func openAppSettings() {
    if let url = URL(string: UIApplication.openSettingsURLString) {
        UIApplication.shared.open(url)
    }
}

#Preview("Request Location") {
    PermissionRequestView(
        permissionType: .location,
        onRequestPermission: { },
        onSkip: { }
    )
}

#Preview("Request Motion") {
    PermissionRequestView(
        permissionType: .motion,
        onRequestPermission: { },
        onSkip: { }
    )
}

#Preview("Permission Denied") {
    PermissionDeniedView(
        permissionType: .location,
        onOpenSettings: { },
        onContinue: { }
    )
}
