import SwiftUI

// MARK: - App Configuration URLs
private enum AppURLs {
    static let gitHubIssues = URL(string: "https://github.com/jtdub/ams-eval-feedback/issues")
    static let gitHubFeedback = URL(string: "https://github.com/jtdub/ams-eval-feedback")
    static let privacyPolicy = URL(string: "https://www.jtdub.com/apps/privacy/ams-eval/")
}

/// Settings view
@MainActor
struct SettingsView: View {
    @State private var cloudSyncService = CloudSyncService()

    /// App version from bundle
    private var appVersion: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (\(build))"
    }

    /// Whether altitude calibration has been set
    private var isCalibrated: Bool {
        let offset = UserDefaults.standard.double(forKey: "altitudeCalibrationOffset")
        let date = UserDefaults.standard.object(forKey: "lastCalibrationDate") as? Date
        return offset != 0 || date != nil
    }

    /// Check if altitude calibration is set
    private var calibrationStatus: String {
        isCalibrated ? String(localized: "Calibrated") : String(localized: "Default")
    }

    /// Calibration offset for display
    private var calibrationOffset: String {
        let offset = UserDefaults.standard.double(forKey: "altitudeCalibrationOffset")
        if offset == 0 {
            return String(localized: "No offset")
        }
        return String(format: "%+.0f m", offset)
    }

    var body: some View {
        NavigationStack {
            List {
                iCloudSyncSection

                altitudeSection

                aboutSection

                supportSection
            }
            .navigationTitle("Settings")
        }
    }

    // MARK: - iCloud Sync Section

    @ViewBuilder
    private var iCloudSyncSection: some View {
        Section("iCloud Sync") {
            // Status row
            HStack {
                Label("Status", systemImage: "icloud.fill")
                Spacer()
                Text(cloudSyncService.status.description)
                    .foregroundStyle(.secondary)
                Image(systemName: cloudSyncService.status.iconName)
                    .foregroundStyle(syncStatusColor)
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("iCloud sync status")
            .accessibilityValue(cloudSyncService.status.accessibilityLabel)

            // Last sync row
            HStack {
                Label("Last Sync", systemImage: "clock")
                Spacer()
                Text(cloudSyncService.formattedLastSync)
                    .foregroundStyle(.secondary)
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Last sync")
            .accessibilityValue(cloudSyncService.formattedLastSync)

            // Sync button
            Button {
                cloudSyncService.triggerSync()
            } label: {
                Label("Sync Now", systemImage: "arrow.triangle.2.circlepath")
            }
            .accessibilityHint("Triggers a manual sync with iCloud")
        }
    }

    private var syncStatusColor: Color {
        switch cloudSyncService.status {
        case .synced: return AppColors.SyncStatus.synced
        case .syncing: return AppColors.SyncStatus.syncing
        case .offline: return AppColors.SyncStatus.offline
        case .error: return AppColors.SyncStatus.error
        }
    }

    // MARK: - Altitude Section

    @ViewBuilder
    private var altitudeSection: some View {
        Section("Altitude") {
            NavigationLink {
                AltitudeCalibrationView()
            } label: {
                HStack {
                    Label("Calibration", systemImage: "barometer")
                    Spacer()
                    VStack(alignment: .trailing, spacing: 2) {
                        Text(calibrationStatus)
                            .foregroundStyle(.secondary)
                        if isCalibrated {
                            Text(calibrationOffset)
                                .font(.caption)
                                .foregroundStyle(.tertiary)
                        }
                    }
                }
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Altitude calibration")
            .accessibilityValue("\(calibrationStatus), \(calibrationOffset)")
            .accessibilityHint("Opens altitude calibration settings")
        }
    }

    // MARK: - About Section

    @ViewBuilder
    private var aboutSection: some View {
        Section("About") {
            HStack {
                Label("Version", systemImage: "info.circle")
                Spacer()
                Text(appVersion)
                    .foregroundStyle(.secondary)
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("App version")
            .accessibilityValue(appVersion)

            NavigationLink {
                LakeLouiseInfoView()
            } label: {
                Label("Lake Louise Score Info", systemImage: "doc.text")
            }
            .accessibilityHint("Learn about the Lake Louise scoring system")

            NavigationLink {
                DisclaimerView()
            } label: {
                Label("Medical Disclaimer", systemImage: "exclamationmark.shield")
            }
            .accessibilityHint("View important medical disclaimer information")

            if let privacyURL = AppURLs.privacyPolicy {
                Link(destination: privacyURL) {
                    HStack {
                        Label("Privacy Policy", systemImage: "hand.raised")
                        Spacer()
                        Image(systemName: "arrow.up.right.square")
                            .foregroundStyle(.secondary)
                    }
                }
                .accessibilityHint("Opens privacy policy in browser")
            }
        }
    }

    // MARK: - Support Section

    @ViewBuilder
    private var supportSection: some View {
        Section("Support") {
            if let issuesURL = AppURLs.gitHubIssues {
                Link(destination: issuesURL) {
                    HStack {
                        Label("Report Issue", systemImage: "ladybug")
                        Spacer()
                        Image(systemName: "arrow.up.right.square")
                            .foregroundStyle(.secondary)
                    }
                }
                .accessibilityHint("Opens GitHub to report an issue")
            }

            if let feedbackURL = AppURLs.gitHubFeedback {
                Link(destination: feedbackURL) {
                    HStack {
                        Label("Feedback & Questions", systemImage: "bubble.left.and.bubble.right")
                        Spacer()
                        Image(systemName: "arrow.up.right.square")
                            .foregroundStyle(.secondary)
                    }
                }
                .accessibilityHint("Opens GitHub page for feedback and questions")
            }
        }
    }
}

// MARK: - Supporting Views

private struct LakeLouiseInfoView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("About the Lake Louise Score")
                    .font(.headline)

                Text("The Lake Louise Acute Mountain Sickness Score is a standardized questionnaire developed through international consensus to diagnose altitude sickness.")

                Text("History")
                    .font(.headline)
                    .padding(.top)

                Text("The scoring system was first developed at a consensus meeting in Lake Louise, Canada in 1991. It was revised in 2018 to improve accuracy and simplify the assessment.")

                Text("Citation")
                    .font(.headline)
                    .padding(.top)

                Text("Roach RC, Hackett PH, Oelz O, et al. The 2018 Lake Louise Acute Mountain Sickness Score. High Alt Med Biol. 2018;19(1):4-6.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding()
        }
        .navigationTitle("Lake Louise Score")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct DisclaimerView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Medical Disclaimer")
                    .font(.headline)

                Text("This application is intended for informational and educational purposes only. It is not intended to be a substitute for professional medical advice, diagnosis, or treatment.")

                Text("Important Points")
                    .font(.headline)
                    .padding(.top)

                VStack(alignment: .leading, spacing: 8) {
                    DisclaimerPoint("Always seek the advice of a qualified healthcare provider with any questions you may have regarding a medical condition.")
                    DisclaimerPoint("Never disregard professional medical advice or delay in seeking it because of something you have read in this app.")
                    DisclaimerPoint("If you think you may have a medical emergency, call your doctor or emergency services immediately.")
                    DisclaimerPoint("The use of any information provided in this app is solely at your own risk.")
                }

                Text("Altitude-Specific Warning")
                    .font(.headline)
                    .padding(.top)

                Text("Acute Mountain Sickness can progress rapidly to life-threatening conditions including High Altitude Cerebral Edema (HACE) and High Altitude Pulmonary Edema (HAPE). When in doubt, descend immediately and seek medical attention.")
                    .foregroundStyle(.red)
            }
            .padding()
        }
        .navigationTitle("Disclaimer")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct DisclaimerPoint: View {
    let text: String

    init(_ text: String) {
        self.text = text
    }

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "exclamationmark.circle.fill")
                .foregroundStyle(.orange)
                .font(.caption)
            Text(text)
                .font(.subheadline)
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    SettingsView()
}
