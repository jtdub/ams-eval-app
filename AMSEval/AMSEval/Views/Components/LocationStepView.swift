import SwiftUI

/// Location and altitude capture step in evaluation flow
struct LocationStepView: View {
    @Bindable var altitudeManager: AltitudeManager
    @Binding var locationName: String
    @Binding var manualAltitude: String
    @Binding var useManualAltitude: Bool

    @State private var showingPermissionAlert = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Header
                VStack(alignment: .leading, spacing: 8) {
                    Label("Location & Altitude", systemImage: "mountain.2.fill")
                        .font(.title2.bold())

                    Text("Record your current altitude and location for accurate monitoring.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                // Altitude section
                altitudeSection

                // Coordinates section
                if !useManualAltitude {
                    coordinatesSection
                }

                // Pressure section
                if let pressure = altitudeManager.formattedPressure, !useManualAltitude {
                    pressureSection(pressure: pressure)
                }

                // Location name section
                locationNameSection

                // Manual altitude toggle
                manualAltitudeSection
            }
            .padding()
        }
        .task {
            if !useManualAltitude {
                await altitudeManager.startDetection()
            }
        }
        .onDisappear {
            altitudeManager.stopDetection()
        }
        .alert("Location Permission Required", isPresented: $showingPermissionAlert) {
            Button("Open Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            Button("Continue Without Location", role: .cancel) {
                useManualAltitude = true
            }
        } message: {
            Text("Location access helps record accurate altitude data. You can enable it in Settings or enter altitude manually.")
        }
        .onChange(of: altitudeManager.locationService.isDenied) { _, isDenied in
            if isDenied && !useManualAltitude {
                showingPermissionAlert = true
            }
        }
    }

    // MARK: - Altitude Section

    private var altitudeSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Altitude", systemImage: "arrow.up.to.line")
                .font(.headline)

            if useManualAltitude {
                manualAltitudeInput
            } else if altitudeManager.isDetecting {
                loadingView
            } else if let altitude = altitudeManager.formattedAltitude {
                detectedAltitudeView(altitude: altitude)
            } else {
                noAltitudeView
            }
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var manualAltitudeInput: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                TextField("Enter altitude", text: $manualAltitude)
                    .keyboardType(.numberPad)
                    .textFieldStyle(.roundedBorder)
                    .frame(maxWidth: 150)

                Text("meters")
                    .foregroundStyle(.secondary)
            }

            if let altitude = Int(manualAltitude), altitude > 0 {
                Text("≈ \(Int(Double(altitude) * 3.28084)) feet")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var loadingView: some View {
        HStack(spacing: 12) {
            ProgressView()
            Text("Detecting altitude...")
                .foregroundStyle(.secondary)
        }
    }

    private func detectedAltitudeView(altitude: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(altitude)
                    .font(.system(size: 36, weight: .bold, design: .rounded))

                if let source = altitudeManager.altitudeSource {
                    sourceLabel(source)
                }
            }

            if let accuracy = altitudeManager.locationService.verticalAccuracy {
                Text("Accuracy: ±\(Int(accuracy))m")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Button {
                Task {
                    await altitudeManager.refresh()
                }
            } label: {
                Label("Refresh", systemImage: "arrow.clockwise")
                    .font(.subheadline)
            }
        }
    }

    private func sourceLabel(_ source: AltitudeSource) -> some View {
        HStack(spacing: 4) {
            Image(systemName: source.icon)
            Text(source.rawValue)
        }
        .font(.caption)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(sourceColor(source).opacity(0.2))
        .foregroundStyle(sourceColor(source))
        .clipShape(Capsule())
    }

    private func sourceColor(_ source: AltitudeSource) -> Color {
        switch source {
        case .hybrid: return .green
        case .gps: return .blue
        case .barometric: return .orange
        case .manual: return .purple
        }
    }

    private var noAltitudeView: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Unable to detect altitude")
                .foregroundStyle(.secondary)

            HStack(spacing: 12) {
                Button("Retry") {
                    Task {
                        await altitudeManager.refresh()
                    }
                }
                .buttonStyle(.bordered)

                Button("Enter Manually") {
                    useManualAltitude = true
                }
                .buttonStyle(.bordered)
            }
        }
    }

    // MARK: - Coordinates Section

    private var coordinatesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Coordinates", systemImage: "mappin.and.ellipse")
                .font(.headline)

            if let coords = altitudeManager.formattedCoordinates {
                Text(coords)
                    .font(.system(.body, design: .monospaced))
            } else if altitudeManager.isDetecting {
                HStack(spacing: 12) {
                    ProgressView()
                    Text("Detecting...")
                        .foregroundStyle(.secondary)
                }
            } else {
                Text("Not available")
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Pressure Section

    private func pressureSection(pressure: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Barometric Pressure", systemImage: "barometer")
                .font(.headline)

            Text(pressure)
                .font(.system(.body, design: .monospaced))
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Location Name Section

    private var locationNameSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Location Name (Optional)", systemImage: "text.cursor")
                .font(.headline)

            TextField("e.g., Base Camp, Camp 2", text: $locationName)
                .textFieldStyle(.roundedBorder)

            Text("Add a name to help identify this location later")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Manual Altitude Section

    private var manualAltitudeSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Toggle(isOn: $useManualAltitude) {
                Label("Enter altitude manually", systemImage: "pencil")
            }
            .onChange(of: useManualAltitude) { _, isManual in
                if isManual {
                    altitudeManager.stopDetection()
                } else {
                    manualAltitude = ""
                    Task {
                        await altitudeManager.startDetection()
                    }
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

#Preview {
    LocationStepView(
        altitudeManager: AltitudeManager(),
        locationName: .constant(""),
        manualAltitude: .constant(""),
        useManualAltitude: .constant(false)
    )
}
