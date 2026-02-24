import SwiftUI

/// Reusable error state view with customizable actions
@MainActor
struct ErrorStateView: View {
    let title: String
    let message: String
    let systemImage: String
    var retryAction: (() -> Void)?
    var retryLabel: String = "Try Again"
    var fallbackAction: (() -> Void)?
    var fallbackLabel: String?

    var body: some View {
        ContentUnavailableView {
            Label(title, systemImage: systemImage)
        } description: {
            Text(message)
        } actions: {
            actionButtons
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title). \(message)")
    }

    @ViewBuilder
    private var actionButtons: some View {
        if retryAction != nil || fallbackAction != nil {
            VStack(spacing: 12) {
                if let retryAction {
                    Button(retryLabel, action: retryAction)
                        .buttonStyle(.borderedProminent)
                        .accessibilityIdentifier("errorRetryButton")
                }

                if let fallbackAction, let fallbackLabel {
                    Button(fallbackLabel, action: fallbackAction)
                        .buttonStyle(.bordered)
                        .accessibilityIdentifier("errorFallbackButton")
                }
            }
        }
    }
}

// MARK: - Convenience Initializers

extension ErrorStateView {
    /// Creates an error state for location permission denied
    static func locationPermissionDenied(
        openSettings: @escaping () -> Void,
        continueWithoutLocation: @escaping () -> Void
    ) -> ErrorStateView {
        ErrorStateView(
            title: "Location Access Required",
            message: "Enable location access in Settings to automatically detect your altitude.",
            systemImage: "location.slash.fill",
            retryAction: openSettings,
            retryLabel: "Open Settings",
            fallbackAction: continueWithoutLocation,
            fallbackLabel: "Enter Manually"
        )
    }

    /// Creates an error state for sync failures
    static func syncError(retry: @escaping () -> Void) -> ErrorStateView {
        ErrorStateView(
            title: "Sync Failed",
            message: "Unable to sync with iCloud. Your data is saved locally and will sync when possible.",
            systemImage: "icloud.slash.fill",
            retryAction: retry,
            retryLabel: "Retry Sync"
        )
    }

    /// Creates an error state for PDF export failures
    static func exportError(retry: @escaping () -> Void) -> ErrorStateView {
        ErrorStateView(
            title: "Export Failed",
            message: "Unable to generate the PDF report. Please try again.",
            systemImage: "doc.fill.badge.exclamationmark",
            retryAction: retry,
            retryLabel: "Try Again"
        )
    }

    /// Creates an error state for generic network errors
    static func networkError(retry: @escaping () -> Void) -> ErrorStateView {
        ErrorStateView(
            title: "Connection Error",
            message: "Unable to connect. Please check your internet connection and try again.",
            systemImage: "wifi.slash",
            retryAction: retry,
            retryLabel: "Try Again"
        )
    }
}

#Preview("Generic Error") {
    ErrorStateView(
        title: "Something Went Wrong",
        message: "An unexpected error occurred. Please try again.",
        systemImage: "exclamationmark.triangle.fill",
        retryAction: { print("Retry") },
        fallbackAction: { print("Fallback") },
        fallbackLabel: "Go Back"
    )
}

#Preview("Location Denied") {
    ErrorStateView.locationPermissionDenied(
        openSettings: { print("Open settings") },
        continueWithoutLocation: { print("Continue") }
    )
}

#Preview("Sync Error") {
    ErrorStateView.syncError(retry: { print("Retry") })
}
