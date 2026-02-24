import SwiftUI

/// Settings view
struct SettingsView: View {
    /// Check if altitude calibration is set
    private var calibrationStatus: String {
        let offset = UserDefaults.standard.double(forKey: "altitudeCalibrationOffset")
        let date = UserDefaults.standard.object(forKey: "lastCalibrationDate") as? Date
        if offset != 0 || date != nil {
            return "Calibrated"
        }
        return "Default"
    }

    var body: some View {
        NavigationStack {
            List {
                // iCloud Sync section
                Section("iCloud Sync") {
                    HStack {
                        Label("Status", systemImage: "icloud.fill")
                        Spacer()
                        Text("Synced")
                            .foregroundStyle(.secondary)
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                    }

                    HStack {
                        Label("Last Sync", systemImage: "clock")
                        Spacer()
                        Text("Just now")
                            .foregroundStyle(.secondary)
                    }

                    Button {
                        // TODO: Trigger manual sync
                    } label: {
                        Label("Sync Now", systemImage: "arrow.triangle.2.circlepath")
                    }
                }

                // Altitude section
                Section("Altitude") {
                    NavigationLink {
                        AltitudeCalibrationView()
                    } label: {
                        HStack {
                            Label("Calibration", systemImage: "barometer")
                            Spacer()
                            Text(calibrationStatus)
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                // About section
                Section("About") {
                    HStack {
                        Label("Version", systemImage: "info.circle")
                        Spacer()
                        Text("1.0.0")
                            .foregroundStyle(.secondary)
                    }

                    NavigationLink {
                        LakeLouiseInfoView()
                    } label: {
                        Label("Lake Louise Score Info", systemImage: "doc.text")
                    }

                    NavigationLink {
                        DisclaimerView()
                    } label: {
                        Label("Medical Disclaimer", systemImage: "exclamationmark.shield")
                    }

                    Link(destination: URL(string: "https://example.com/privacy")!) {
                        HStack {
                            Label("Privacy Policy", systemImage: "hand.raised")
                            Spacer()
                            Image(systemName: "arrow.up.right.square")
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                // Support section
                Section("Support") {
                    Link(destination: URL(string: "mailto:support@example.com")!) {
                        HStack {
                            Label("Send Feedback", systemImage: "envelope")
                            Spacer()
                            Image(systemName: "arrow.up.right.square")
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("Settings")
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
    }
}

#Preview {
    SettingsView()
}
