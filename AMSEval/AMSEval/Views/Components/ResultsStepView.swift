import SwiftUI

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
