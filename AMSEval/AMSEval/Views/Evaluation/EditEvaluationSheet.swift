import SwiftUI
import SwiftData

/// Sheet for editing an existing evaluation
struct EditEvaluationSheet: View {
    @Bindable var evaluation: Evaluation
    @Environment(\.dismiss) private var dismiss

    // Editable state
    @State private var headache: Int
    @State private var gastrointestinal: Int
    @State private var fatigue: Int
    @State private var dizziness: Int
    @State private var spo2Text: String
    @State private var heartRateText: String
    @State private var notes: String

    // Validation errors
    @State private var spo2Error: String?
    @State private var heartRateError: String?

    init(evaluation: Evaluation) {
        self.evaluation = evaluation
        _headache = State(initialValue: evaluation.lakeLouiseScore.headache)
        _gastrointestinal = State(initialValue: evaluation.lakeLouiseScore.gastrointestinal)
        _fatigue = State(initialValue: evaluation.lakeLouiseScore.fatigue)
        _dizziness = State(initialValue: evaluation.lakeLouiseScore.dizziness)
        _spo2Text = State(initialValue: evaluation.vitals.spo2.map { String($0) } ?? "")
        _heartRateText = State(initialValue: evaluation.vitals.heartRate.map { String($0) } ?? "")
        _notes = State(initialValue: evaluation.notes ?? "")
    }

    var body: some View {
        NavigationStack {
            Form {
                // Lake Louise Score Section
                Section("Lake Louise Score") {
                    ScorePickerRow(
                        title: "Headache",
                        score: $headache,
                        descriptions: LakeLouiseScore.headacheDescriptions
                    )
                    ScorePickerRow(
                        title: "GI Symptoms",
                        score: $gastrointestinal,
                        descriptions: LakeLouiseScore.gastrointestinalDescriptions
                    )
                    ScorePickerRow(
                        title: "Fatigue",
                        score: $fatigue,
                        descriptions: LakeLouiseScore.fatigueDescriptions
                    )
                    ScorePickerRow(
                        title: "Dizziness",
                        score: $dizziness,
                        descriptions: LakeLouiseScore.dizzinessDescriptions
                    )
                }

                // Score Preview
                Section {
                    HStack {
                        Text("Total Score")
                        Spacer()
                        Text("\(totalScore)/12")
                            .fontWeight(.bold)
                    }
                    HStack {
                        Text("Severity")
                        Spacer()
                        AMSSeverityBadge(severity: previewSeverity)
                    }
                }

                // Vitals Section
                Section("Vitals (Optional)") {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text("SpO2")
                            Spacer()
                            TextField("e.g., 92", text: $spo2Text)
                                .keyboardType(.numberPad)
                                .multilineTextAlignment(.trailing)
                                .frame(width: 80)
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

                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text("Heart Rate")
                            Spacer()
                            TextField("e.g., 85", text: $heartRateText)
                                .keyboardType(.numberPad)
                                .multilineTextAlignment(.trailing)
                                .frame(width: 80)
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

                // Notes Section
                Section("Notes") {
                    TextField("Optional notes...", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("Edit Evaluation")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveChanges()
                    }
                    .disabled(!isValid)
                }
            }
        }
    }

    private var totalScore: Int {
        headache + gastrointestinal + fatigue + dizziness
    }

    private var previewSeverity: AMSSeverity {
        let score = LakeLouiseScore(
            headache: headache,
            gastrointestinal: gastrointestinal,
            fatigue: fatigue,
            dizziness: dizziness
        )
        return score.severity
    }

    private var isValid: Bool {
        spo2Error == nil && heartRateError == nil
    }

    private func validateSpO2(_ value: String) {
        if value.isEmpty {
            spo2Error = nil
            return
        }

        guard let intValue = Int(value) else {
            spo2Error = "Enter a valid number"
            return
        }

        if intValue < 0 || intValue > 100 {
            spo2Error = "Must be 0-100"
        } else {
            spo2Error = nil
        }
    }

    private func validateHeartRate(_ value: String) {
        if value.isEmpty {
            heartRateError = nil
            return
        }

        guard let intValue = Int(value) else {
            heartRateError = "Enter a valid number"
            return
        }

        if intValue < 30 || intValue > 250 {
            heartRateError = "Must be 30-250"
        } else {
            heartRateError = nil
        }
    }

    private func saveChanges() {
        // Update Lake Louise Score
        evaluation.lakeLouiseScore = LakeLouiseScore(
            headache: headache,
            gastrointestinal: gastrointestinal,
            fatigue: fatigue,
            dizziness: dizziness
        )

        // Update Vitals
        let spo2 = spo2Text.isEmpty ? nil : Int(spo2Text)
        let heartRate = heartRateText.isEmpty ? nil : Int(heartRateText)
        evaluation.vitals = Vitals(spo2: spo2, heartRate: heartRate)

        // Update Notes
        evaluation.notes = notes.isEmpty ? nil : notes

        // Update modification timestamp
        evaluation.modifiedAt = Date()

        dismiss()
    }
}

/// Row with a picker for selecting a score value
private struct ScorePickerRow: View {
    let title: String
    @Binding var score: Int
    let descriptions: [Int: String]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)

            Picker(title, selection: $score) {
                ForEach(0..<4) { value in
                    Text("\(value) - \(descriptions[value] ?? "")")
                        .tag(value)
                }
            }
            .pickerStyle(.menu)
            .labelsHidden()
        }
    }
}

#Preview {
    EditEvaluationSheet(evaluation: Evaluation(
        vitals: Vitals(spo2: 85, heartRate: 92),
        lakeLouiseScore: LakeLouiseScore(headache: 2, gastrointestinal: 1, fatigue: 1, dizziness: 1),
        notes: "Test notes"
    ))
}
