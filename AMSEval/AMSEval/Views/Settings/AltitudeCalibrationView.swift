import SwiftUI

/// View for calibrating barometric altitude
struct AltitudeCalibrationView: View {
    @State private var altitudeService = AltitudeService()
    @State private var knownAltitude = ""
    @State private var locationName = ""
    @State private var showingResetConfirmation = false
    @State private var showingCalibrationSuccess = false

    var body: some View {
        List {
            // Current readings section
            Section {
                currentReadingsContent
            } header: {
                Text("Current Readings")
            } footer: {
                Text("Barometric altitude is calculated from atmospheric pressure and may drift over time due to weather changes.")
            }

            // Calibration section
            Section {
                calibrationContent
            } header: {
                Text("Calibrate")
            } footer: {
                Text("Enter your known altitude at the current location to calibrate the barometer. This works best at marked locations like trailheads or camps.")
            }

            // Last calibration section
            if altitudeService.isCalibrated {
                Section("Last Calibration") {
                    lastCalibrationContent
                }
            }

            // Reset section
            Section {
                Button(role: .destructive) {
                    showingResetConfirmation = true
                } label: {
                    Label("Reset to Default", systemImage: "arrow.counterclockwise")
                }
                .disabled(!altitudeService.isCalibrated)
            }
        }
        .navigationTitle("Altitude Calibration")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            altitudeService.startUpdates()
        }
        .onDisappear {
            altitudeService.stopUpdates()
        }
        .confirmationDialog("Reset Calibration", isPresented: $showingResetConfirmation) {
            Button("Reset to Default", role: .destructive) {
                altitudeService.resetCalibration()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("This will remove your calibration offset and return to default altitude calculations.")
        }
        .alert("Calibration Complete", isPresented: $showingCalibrationSuccess) {
            Button("OK") { }
        } message: {
            Text("Altitude calibrated to \(knownAltitude) meters.")
        }
    }

    // MARK: - Current Readings Content

    private var currentReadingsContent: some View {
        Group {
            HStack {
                Label("Pressure", systemImage: "barometer")
                Spacer()
                if let pressure = altitudeService.currentPressure {
                    Text(String(format: "%.1f hPa", pressure))
                        .foregroundStyle(.secondary)
                } else {
                    Text("Detecting...")
                        .foregroundStyle(.secondary)
                }
            }

            HStack {
                Label("Raw Altitude", systemImage: "arrow.up.to.line")
                Spacer()
                if let altitude = altitudeService.rawAltitude {
                    Text("\(Int(altitude)) m")
                        .foregroundStyle(.secondary)
                } else {
                    Text("--")
                        .foregroundStyle(.secondary)
                }
            }

            HStack {
                Label("Calibrated Altitude", systemImage: "checkmark.circle")
                Spacer()
                if let altitude = altitudeService.calibratedAltitude {
                    Text("\(Int(altitude)) m")
                        .foregroundStyle(.secondary)
                        .fontWeight(.semibold)
                } else {
                    Text("--")
                        .foregroundStyle(.secondary)
                }
            }

            HStack {
                Label("Calibration Offset", systemImage: "plusminus")
                Spacer()
                Text("\(Int(altitudeService.calibrationOffset)) m")
                    .foregroundStyle(.secondary)
            }
        }
    }

    // MARK: - Calibration Content

    private var calibrationContent: some View {
        Group {
            VStack(alignment: .leading, spacing: 8) {
                Text("Known Altitude")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                HStack {
                    TextField("Enter altitude", text: $knownAltitude)
                        .keyboardType(.numberPad)
                        .textFieldStyle(.roundedBorder)

                    Text("meters")
                        .foregroundStyle(.secondary)
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Location Name (Optional)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                TextField("e.g., Trailhead, Base Camp", text: $locationName)
                    .textFieldStyle(.roundedBorder)
            }

            Button {
                calibrate()
            } label: {
                Label("Calibrate Now", systemImage: "checkmark.circle.fill")
            }
            .disabled(knownAltitude.isEmpty || Int(knownAltitude) == nil)
        }
    }

    // MARK: - Last Calibration Content

    private var lastCalibrationContent: some View {
        Group {
            if let date = altitudeService.lastCalibrationDate {
                HStack {
                    Label("Date", systemImage: "calendar")
                    Spacer()
                    Text(date, style: .date)
                        .foregroundStyle(.secondary)
                }
            }

            if let name = altitudeService.calibrationLocationName, !name.isEmpty {
                HStack {
                    Label("Location", systemImage: "mappin")
                    Spacer()
                    Text(name)
                        .foregroundStyle(.secondary)
                }
            }

            HStack {
                Label("Offset Applied", systemImage: "plusminus")
                Spacer()
                Text("\(Int(altitudeService.calibrationOffset)) m")
                    .foregroundStyle(.secondary)
            }
        }
    }

    // MARK: - Actions

    private func calibrate() {
        guard let altitude = Double(knownAltitude) else { return }

        altitudeService.calibrate(
            toKnownAltitude: altitude,
            locationName: locationName.isEmpty ? nil : locationName
        )

        showingCalibrationSuccess = true
        knownAltitude = ""
        locationName = ""
    }
}

#Preview {
    NavigationStack {
        AltitudeCalibrationView()
    }
}
