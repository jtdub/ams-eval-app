import SwiftUI

// MARK: - Results Step View

@MainActor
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

    @ViewBuilder
    private func locationSection(_ location: LocationData) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Location")
                .font(.headline)

            if let altitude = location.formattedAltitude {
                LocationAltitudeRow(altitude: altitude, source: location.altitudeSource)
            }
            if let coords = location.formattedCoordinates {
                LocationInfoRow(icon: "location.fill", label: String(localized: "Coordinates"),
                                value: coords, accessibilityLabel: "Coordinates: \(coords)")
            }
            if let name = location.locationName, !name.isEmpty {
                LocationInfoRow(icon: "mappin", label: String(localized: "Location"),
                                value: name, accessibilityLabel: "Location name: \(name)")
            }
            if let pressure = location.barometricPressure {
                LocationInfoRow(
                    icon: "barometer", label: String(localized: "Pressure"),
                    value: String(format: "%.1f hPa", pressure),
                    accessibilityLabel: "Barometric pressure: \(String(format: "%.1f", pressure)) hectopascals"
                )
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    @ViewBuilder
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
        .background(AppColors.Severity.cardBackground(for: score.severity))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Evaluation summary: \(score.severity.rawValue), Lake Louise Score \(score.totalScore) out of 12")
        .accessibilityHint(score.severity.accessibilityDescription)
    }

    @ViewBuilder
    private var scoreBreakdownSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Score Breakdown")
                .font(.headline)

            ScoreBreakdownRow(
                title: String(localized: "Headache"),
                score: score.headache,
                description: LakeLouiseScore.headacheDescriptions[score.headache],
                isRequired: true
            )
            ScoreBreakdownRow(
                title: String(localized: "GI Symptoms"),
                score: score.gastrointestinal,
                description: LakeLouiseScore.gastrointestinalDescriptions[score.gastrointestinal]
            )
            ScoreBreakdownRow(
                title: String(localized: "Fatigue"),
                score: score.fatigue,
                description: LakeLouiseScore.fatigueDescriptions[score.fatigue]
            )
            ScoreBreakdownRow(
                title: String(localized: "Dizziness"),
                score: score.dizziness,
                description: LakeLouiseScore.dizzinessDescriptions[score.dizziness]
            )
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    @ViewBuilder
    private var vitalsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Vitals")
                .font(.headline)

            if let spo2 = vitals.spo2 {
                HStack {
                    Label("SpO2", systemImage: "heart.fill")
                        .foregroundStyle(AppColors.spo2Color(for: spo2))
                    Spacer()
                    Text("\(spo2)%")
                        .fontWeight(.semibold)
                }
                .accessibilityElement(children: .combine)
                .accessibilityLabel("Oxygen saturation: \(spo2) percent")
            }
            if let hr = vitals.heartRate {
                HStack {
                    Label("Heart Rate", systemImage: "waveform.path.ecg")
                    Spacer()
                    Text("\(hr) bpm")
                        .fontWeight(.semibold)
                }
                .accessibilityElement(children: .combine)
                .accessibilityLabel("Heart rate: \(hr) beats per minute")
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    @ViewBuilder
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
                .accessibilityElement(children: .combine)
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Recommendations for \(score.severity.rawValue)")
    }

    @ViewBuilder
    private var notesSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Notes (Optional)")
                .font(.headline)
            TextField("Add any additional observations...", text: $notes, axis: .vertical)
                .lineLimit(3...6)
                .textFieldStyle(.roundedBorder)
                .accessibilityLabel("Notes")
                .accessibilityHint("Add any additional observations about this evaluation")
        }
    }

    private var recommendationsForSeverity: [String] {
        switch score.severity {
        case .none:
            return [
                String(localized: "Continue normal activities"),
                String(localized: "Stay well hydrated (3-4L/day)"),
                String(localized: "Monitor for any symptom changes")
            ]
        case .mild:
            return [
                String(localized: "Do not ascend further"),
                String(localized: "Rest at current altitude"),
                String(localized: "Hydrate well and use mild analgesics if needed"),
                String(localized: "Reassess every 4-6 hours")
            ]
        case .moderate:
            return [
                String(localized: "Stop all ascent immediately"),
                String(localized: "Consider descent (300-1000m)"),
                String(localized: "Use supplemental oxygen if available"),
                String(localized: "Descend if no improvement in 24 hours")
            ]
        case .severe:
            return [
                String(localized: "IMMEDIATE DESCENT REQUIRED"),
                String(localized: "Descend minimum 500-1000m"),
                String(localized: "Use supplemental oxygen if available"),
                String(localized: "This is a medical emergency")
            ]
        }
    }
}

// MARK: - Score Breakdown Row

@MainActor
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
                .foregroundStyle(AppColors.scoreColor(for: score))
                .frame(width: 30, height: 30)
                .background(AppColors.scoreColor(for: score).opacity(0.2))
                .clipShape(Circle())
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(scoreAccessibilityDescription(symptom: title, score: score, description: description))
        .accessibilityValue(isRequired ? "Required for AMS diagnosis" : "")
    }
}

// MARK: - Location Info Rows

private struct LocationInfoRow: View {
    let icon: String
    let label: String
    let value: String
    let accessibilityLabel: String

    var body: some View {
        HStack {
            Label(label, systemImage: icon)
            Spacer()
            Text(value)
                .font(.caption)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityLabel)
    }
}

private struct LocationAltitudeRow: View {
    let altitude: String
    let source: AltitudeSource?

    var body: some View {
        HStack {
            Label("Altitude", systemImage: "mountain.2.fill")
            Spacer()
            VStack(alignment: .trailing) {
                Text(altitude)
                    .fontWeight(.semibold)
                if let source = source {
                    Text(source.rawValue)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Altitude: \(altitude)")
    }
}
