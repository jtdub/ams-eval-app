import SwiftUI
import SwiftData

/// Detail view for a single evaluation
struct EvaluationDetailView: View {
    @Bindable var evaluation: Evaluation
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var showingDeleteConfirmation = false
    @State private var showingEditSheet = false

    var body: some View {
        List {
            // Header with date and severity
            Section {
                VStack(alignment: .center, spacing: 12) {
                    Text(evaluation.formattedTimestamp)
                        .font(.headline)

                    AMSSeverityBadge(severity: evaluation.severity)

                    Text("Lake Louise Score: \(evaluation.totalScore)")
                        .font(.title2)
                        .fontWeight(.bold)
                }
                .frame(maxWidth: .infinity)
                .listRowBackground(Color.clear)
            }

            // Lake Louise Score breakdown
            Section("Lake Louise Score") {
                ScoreRow(
                    title: "Headache",
                    score: evaluation.lakeLouiseScore.headache,
                    description: LakeLouiseScore.headacheDescriptions[evaluation.lakeLouiseScore.headache]
                )
                ScoreRow(
                    title: "GI Symptoms",
                    score: evaluation.lakeLouiseScore.gastrointestinal,
                    description: LakeLouiseScore.gastrointestinalDescriptions[evaluation.lakeLouiseScore.gastrointestinal]
                )
                ScoreRow(
                    title: "Fatigue",
                    score: evaluation.lakeLouiseScore.fatigue,
                    description: LakeLouiseScore.fatigueDescriptions[evaluation.lakeLouiseScore.fatigue]
                )
                ScoreRow(
                    title: "Dizziness",
                    score: evaluation.lakeLouiseScore.dizziness,
                    description: LakeLouiseScore.dizzinessDescriptions[evaluation.lakeLouiseScore.dizziness]
                )
            }

            // Vitals
            if evaluation.vitals.hasData {
                Section("Vitals") {
                    if let spo2 = evaluation.vitals.spo2 {
                        HStack {
                            Label("SpO2", systemImage: "heart.fill")
                                .foregroundStyle(.red)
                            Spacer()
                            Text("\(spo2)%")
                                .fontWeight(.semibold)
                        }
                    }
                    if let heartRate = evaluation.vitals.heartRate {
                        HStack {
                            Label("Heart Rate", systemImage: "waveform.path.ecg")
                            Spacer()
                            Text("\(heartRate) bpm")
                                .fontWeight(.semibold)
                        }
                    }
                }
            }

            // Location
            if let location = evaluation.location, location.hasData {
                Section("Location") {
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
                    if let name = location.locationName {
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
            }

            // Notes
            if let notes = evaluation.notes, !notes.isEmpty {
                Section("Notes") {
                    Text(notes)
                }
            }

            // Recommendations
            Section("Recommendations") {
                ForEach(evaluation.recommendations, id: \.self) { recommendation in
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: evaluation.severity == .severe ? "exclamationmark.triangle.fill" : "checkmark.circle.fill")
                            .foregroundStyle(evaluation.severity == .severe ? .red : .green)
                            .font(.caption)
                        Text(recommendation)
                            .font(.subheadline)
                    }
                }
            }

            // Delete button
            Section {
                Button(role: .destructive) {
                    showingDeleteConfirmation = true
                } label: {
                    Label("Delete Evaluation", systemImage: "trash")
                }
            }
        }
        .navigationTitle("Evaluation Details")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showingEditSheet = true
                } label: {
                    Text("Edit")
                }
            }
        }
        .sheet(isPresented: $showingEditSheet) {
            EditEvaluationSheet(evaluation: evaluation)
        }
        .confirmationDialog(
            "Delete Evaluation?",
            isPresented: $showingDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Delete", role: .destructive) {
                deleteEvaluation()
            }
        } message: {
            Text("This action cannot be undone.")
        }
    }

    private func deleteEvaluation() {
        modelContext.delete(evaluation)
        dismiss()
    }
}

/// Row displaying a single score component
private struct ScoreRow: View {
    let title: String
    let score: Int
    let description: String?

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                if let description = description {
                    Text(description)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
            Text("\(score)/3")
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundStyle(scoreColor)
        }
    }

    var scoreColor: Color {
        switch score {
        case 0: return .green
        case 1: return .yellow
        case 2: return .orange
        case 3: return .red
        default: return .primary
        }
    }
}

#Preview {
    NavigationStack {
        EvaluationDetailView(evaluation: Evaluation(
            location: LocationData(altitude: 4850, altitudeSource: .hybrid, barometricPressure: 565),
            vitals: Vitals(spo2: 85, heartRate: 92),
            lakeLouiseScore: LakeLouiseScore(headache: 2, gastrointestinal: 1, fatigue: 1, dizziness: 1),
            notes: "Mild symptoms, feeling better after rest"
        ))
    }
}
