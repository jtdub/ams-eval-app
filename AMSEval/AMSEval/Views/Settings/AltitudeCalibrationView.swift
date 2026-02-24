import SwiftUI

/// View for calibrating barometric altitude
@MainActor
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
                .accessibilityHint("Removes calibration offset and returns to default altitude calculations")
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

    @ViewBuilder
    private var currentReadingsContent: some View {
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
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Barometric pressure")
        .accessibilityValue(altitudeService.currentPressure.map { String(format: "%.1f hectopascals", $0) } ?? "Detecting")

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
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Raw altitude")
        .accessibilityValue(altitudeService.rawAltitude.map { "\(Int($0)) meters" } ?? "Not available")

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
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Calibrated altitude")
        .accessibilityValue(altitudeService.calibratedAltitude.map { "\(Int($0)) meters" } ?? "Not available")

        HStack {
            Label("Calibration Offset", systemImage: "plusminus")
            Spacer()
            Text("\(Int(altitudeService.calibrationOffset)) m")
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Calibration offset")
        .accessibilityValue("\(Int(altitudeService.calibrationOffset)) meters")
    }

    // MARK: - Calibration Content

    @ViewBuilder
    private var calibrationContent: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Known Altitude")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            HStack {
                TextField("Enter altitude", text: $knownAltitude)
                    .keyboardType(.numberPad)
                    .textFieldStyle(.roundedBorder)
                    .accessibilityLabel("Known altitude in meters")
                    .accessibilityHint("Enter the actual altitude at your current location")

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
                .accessibilityLabel("Location name")
                .accessibilityHint("Optional name for this calibration location")
        }

        Button {
            calibrate()
        } label: {
            Label("Calibrate Now", systemImage: "checkmark.circle.fill")
        }
        .disabled(knownAltitude.isEmpty || Int(knownAltitude) == nil)
        .accessibilityHint("Sets the altitude offset based on the known altitude you entered")
    }

    // MARK: - Last Calibration Content

    @ViewBuilder
    private var lastCalibrationContent: some View {
        if let date = altitudeService.lastCalibrationDate {
            HStack {
                Label("Date", systemImage: "calendar")
                Spacer()
                Text(date, style: .date)
                    .foregroundStyle(.secondary)
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Calibration date")
            .accessibilityValue(date.formatted(date: .long, time: .omitted))
        }

        if let name = altitudeService.calibrationLocationName, !name.isEmpty {
            HStack {
                Label("Location", systemImage: "mappin")
                Spacer()
                Text(name)
                    .foregroundStyle(.secondary)
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Calibration location")
            .accessibilityValue(name)
        }

        HStack {
            Label("Offset Applied", systemImage: "plusminus")
            Spacer()
            Text("\(Int(altitudeService.calibrationOffset)) m")
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Applied offset")
        .accessibilityValue("\(Int(altitudeService.calibrationOffset)) meters")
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
