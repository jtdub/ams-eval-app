import SwiftUI

// MARK: - Score Option Components

/// Reusable score option list for LLS questions
struct ScoreOptionList: View {
    @Binding var score: Int
    let descriptions: [Int: String]

    var body: some View {
        VStack(spacing: 12) {
            ForEach(0..<4) { value in
                ScoreOptionButton(
                    value: value,
                    description: descriptions[value] ?? "",
                    isSelected: score == value
                ) {
                    score = value
                }
            }
        }
    }
}

struct ScoreOptionButton: View {
    let value: Int
    let description: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Text("\(value)")
                    .font(.title2)
                    .fontWeight(.bold)
                    .frame(width: 40)

                Text(description)
                    .font(.body)
                    .multilineTextAlignment(.leading)

                Spacer()

                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.white)
                }
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(isSelected ? Color.accentColor : Color(.secondarySystemBackground))
            .foregroundStyle(isSelected ? .white : .primary)
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - LLS Step Views

struct HeadacheStepView: View {
    @Binding var score: Int

    var body: some View {
        VStack(spacing: 24) {
            Text("Do you have a headache?")
                .font(.title2)
                .fontWeight(.semibold)
                .multilineTextAlignment(.center)

            ScoreOptionList(
                score: $score,
                descriptions: LakeLouiseScore.headacheDescriptions
            )
        }
        .padding()
    }
}

struct GIStepView: View {
    @Binding var score: Int

    var body: some View {
        VStack(spacing: 24) {
            Text("Do you have any gastrointestinal symptoms?")
                .font(.title2)
                .fontWeight(.semibold)
                .multilineTextAlignment(.center)

            ScoreOptionList(
                score: $score,
                descriptions: LakeLouiseScore.gastrointestinalDescriptions
            )
        }
        .padding()
    }
}

struct FatigueStepView: View {
    @Binding var score: Int

    var body: some View {
        VStack(spacing: 24) {
            Text("How fatigued or weak do you feel?")
                .font(.title2)
                .fontWeight(.semibold)
                .multilineTextAlignment(.center)

            ScoreOptionList(
                score: $score,
                descriptions: LakeLouiseScore.fatigueDescriptions
            )
        }
        .padding()
    }
}

struct DizzinessStepView: View {
    @Binding var score: Int

    var body: some View {
        VStack(spacing: 24) {
            Text("Do you feel dizzy or lightheaded?")
                .font(.title2)
                .fontWeight(.semibold)
                .multilineTextAlignment(.center)

            ScoreOptionList(
                score: $score,
                descriptions: LakeLouiseScore.dizzinessDescriptions
            )
        }
        .padding()
    }
}

// MARK: - Vitals Step View

struct VitalsStepView: View {
    @Binding var spo2: Int?
    @Binding var heartRate: Int?

    @State private var spo2Text = ""
    @State private var heartRateText = ""
    @State private var spo2Error: String?
    @State private var heartRateError: String?

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Text("Enter Vitals (Optional)")
                    .font(.title2)
                    .fontWeight(.semibold)

                Text("If you have a pulse oximeter, enter the readings below.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                VStack(alignment: .leading, spacing: 20) {
                    // SpO2 Input
                    VStack(alignment: .leading, spacing: 4) {
                        Text("SpO2 (%)")
                            .font(.subheadline)
                            .fontWeight(.medium)
                        HStack {
                            TextField("e.g., 92", text: $spo2Text)
                                .keyboardType(.numberPad)
                                .textFieldStyle(.roundedBorder)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 6)
                                        .stroke(spo2Error != nil ? Color.red : Color.clear, lineWidth: 2)
                                )
                                .onChange(of: spo2Text) { _, newValue in
                                    validateSpO2(newValue)
                                }
                            Text("%")
                                .foregroundStyle(.secondary)
                        }
                        if let error = spo2Error {
                            Text(error)
                                .font(.caption)
                                .foregroundStyle(.red)
                        }
                    }

                    // Heart Rate Input
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Heart Rate")
                            .font(.subheadline)
                            .fontWeight(.medium)
                        HStack {
                            TextField("e.g., 85", text: $heartRateText)
                                .keyboardType(.numberPad)
                                .textFieldStyle(.roundedBorder)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 6)
                                        .stroke(heartRateError != nil ? Color.red : Color.clear, lineWidth: 2)
                                )
                                .onChange(of: heartRateText) { _, newValue in
                                    validateHeartRate(newValue)
                                }
                            Text("bpm")
                                .foregroundStyle(.secondary)
                        }
                        if let error = heartRateError {
                            Text(error)
                                .font(.caption)
                                .foregroundStyle(.red)
                        }
                    }
                }

                // Tips
                VStack(alignment: .leading, spacing: 8) {
                    Text("Measurement Tips")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundStyle(.secondary)
                    Text("• Warm hands before measuring SpO2")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("• Rest for 2 minutes before taking readings")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("• Remove nail polish for accurate SpO2")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(Color(.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }
            .padding()
        }
    }

    private func validateSpO2(_ value: String) {
        if value.isEmpty {
            spo2 = nil
            spo2Error = nil
            return
        }

        guard let intValue = Int(value) else {
            spo2Error = "Enter a valid number"
            spo2 = nil
            return
        }

        if intValue < 0 || intValue > 100 {
            spo2Error = "Must be between 0 and 100"
            spo2 = nil
        } else {
            spo2Error = nil
            spo2 = intValue
        }
    }

    private func validateHeartRate(_ value: String) {
        if value.isEmpty {
            heartRate = nil
            heartRateError = nil
            return
        }

        guard let intValue = Int(value) else {
            heartRateError = "Enter a valid number"
            heartRate = nil
            return
        }

        if intValue < 30 || intValue > 250 {
            heartRateError = "Must be between 30 and 250"
            heartRate = nil
        } else {
            heartRateError = nil
            heartRate = intValue
        }
    }
}

// MARK: - Results Step View

struct ResultsStepView: View {
    let score: LakeLouiseScore
    let vitals: Vitals
    let locationData: LocationData?
    @Binding var notes: String

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Header with severity
                severityHeader

                // Location Summary
                if let location = locationData, location.hasData {
                    locationSection(location)
                }

                // Score Breakdown
                scoreBreakdownSection

                // Vitals Summary
                if vitals.hasData {
                    vitalsSection
                }

                // Recommendations
                recommendationsSection

                // Notes
                notesSection

                Spacer(minLength: 20)
            }
            .padding()
        }
    }

    private func locationSection(_ location: LocationData) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Location")
                .font(.headline)

            if let altitude = location.formattedAltitude {
                HStack {
                    Label("Altitude", systemImage: "mountain.2.fill")
                    Spacer()
                    VStack(alignment: .trailing) {
                        Text(altitude)
                            .fontWeight(.semibold)
                        if let source = location.altitudeSource {
                            Text(source.rawValue)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }

            if let coords = location.formattedCoordinates {
                HStack {
                    Label("Coordinates", systemImage: "location.fill")
                    Spacer()
                    Text(coords)
                        .font(.caption)
                }
            }

            if let name = location.locationName, !name.isEmpty {
                HStack {
                    Label("Location", systemImage: "mappin")
                    Spacer()
                    Text(name)
                }
            }

            if let pressure = location.barometricPressure {
                HStack {
                    Label("Pressure", systemImage: "barometer")
                    Spacer()
                    Text(String(format: "%.1f hPa", pressure))
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var severityHeader: some View {
        VStack(spacing: 12) {
            Text("Evaluation Summary")
                .font(.title2)
                .fontWeight(.semibold)

            AMSSeverityBadge(severity: score.severity)

            Text("Lake Louise Score: \(score.totalScore)")
                .font(.title)
                .fontWeight(.bold)

            if score.hasAMS {
                Text("AMS criteria met: Headache present with total score ≥ 3")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else if score.headache == 0 && score.totalScore >= 3 {
                Text("No AMS: Headache required for diagnosis")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(backgroundColorForSeverity)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var scoreBreakdownSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Score Breakdown")
                .font(.headline)

            ScoreBreakdownRow(
                title: "Headache",
                score: score.headache,
                description: LakeLouiseScore.headacheDescriptions[score.headache],
                isRequired: true
            )
            ScoreBreakdownRow(
                title: "GI Symptoms",
                score: score.gastrointestinal,
                description: LakeLouiseScore.gastrointestinalDescriptions[score.gastrointestinal]
            )
            ScoreBreakdownRow(
                title: "Fatigue",
                score: score.fatigue,
                description: LakeLouiseScore.fatigueDescriptions[score.fatigue]
            )
            ScoreBreakdownRow(
                title: "Dizziness",
                score: score.dizziness,
                description: LakeLouiseScore.dizzinessDescriptions[score.dizziness]
            )
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var vitalsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Vitals")
                .font(.headline)

            if let spo2 = vitals.spo2 {
                HStack {
                    Label("SpO2", systemImage: "heart.fill")
                        .foregroundStyle(.red)
                    Spacer()
                    Text("\(spo2)%")
                        .fontWeight(.semibold)
                }
            }
            if let hr = vitals.heartRate {
                HStack {
                    Label("Heart Rate", systemImage: "waveform.path.ecg")
                    Spacer()
                    Text("\(hr) bpm")
                        .fontWeight(.semibold)
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var recommendationsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recommendations")
                .font(.headline)

            ForEach(recommendationsForSeverity, id: \.self) { recommendation in
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: score.severity == .severe ? "exclamationmark.triangle.fill" : "checkmark.circle.fill")
                        .foregroundStyle(score.severity == .severe ? .red : .green)
                        .font(.caption)
                    Text(recommendation)
                        .font(.subheadline)
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var notesSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Notes (Optional)")
                .font(.headline)
            TextField("Add any additional observations...", text: $notes, axis: .vertical)
                .lineLimit(3...6)
                .textFieldStyle(.roundedBorder)
        }
    }

    private var backgroundColorForSeverity: Color {
        switch score.severity {
        case .none: return Color.green.opacity(0.15)
        case .mild: return Color.yellow.opacity(0.15)
        case .moderate: return Color.orange.opacity(0.15)
        case .severe: return Color.red.opacity(0.15)
        }
    }

    private var recommendationsForSeverity: [String] {
        switch score.severity {
        case .none:
            return [
                "Continue normal activities",
                "Stay well hydrated (3-4L/day)",
                "Monitor for any symptom changes"
            ]
        case .mild:
            return [
                "Do not ascend further",
                "Rest at current altitude",
                "Hydrate well and use mild analgesics if needed",
                "Reassess every 4-6 hours"
            ]
        case .moderate:
            return [
                "Stop all ascent immediately",
                "Consider descent (300-1000m)",
                "Use supplemental oxygen if available",
                "Descend if no improvement in 24 hours"
            ]
        case .severe:
            return [
                "IMMEDIATE DESCENT REQUIRED",
                "Descend minimum 500-1000m",
                "Use supplemental oxygen if available",
                "This is a medical emergency"
            ]
        }
    }
}

// MARK: - Score Breakdown Row

struct ScoreBreakdownRow: View {
    let title: String
    let score: Int
    let description: String?
    var isRequired: Bool = false

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 4) {
                    Text(title)
                        .font(.subheadline)
                    if isRequired {
                        Text("(Required)")
                            .font(.caption2)
                            .foregroundStyle(.red)
                    }
                }
                if let desc = description {
                    Text(desc)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
            Text("\(score)")
                .font(.headline)
                .fontWeight(.bold)
                .foregroundStyle(colorForScore)
                .frame(width: 30, height: 30)
                .background(colorForScore.opacity(0.2))
                .clipShape(Circle())
        }
    }

    private var colorForScore: Color {
        switch score {
        case 0: return .green
        case 1: return .yellow
        case 2: return .orange
        case 3: return .red
        default: return .primary
        }
    }
}
