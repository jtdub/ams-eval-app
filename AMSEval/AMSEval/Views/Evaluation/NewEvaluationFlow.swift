import SwiftUI
import SwiftData

/// Multi-step flow for creating a new evaluation
struct NewEvaluationFlow: View {
    let person: Person
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    // Evaluation data being collected
    @State private var headache = 0
    @State private var gastrointestinal = 0
    @State private var fatigue = 0
    @State private var dizziness = 0
    @State private var spo2: Int?
    @State private var heartRate: Int?
    @State private var notes = ""

    // Navigation state
    @State private var currentStep = 0
    private let totalSteps = 5

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Progress indicator
                ProgressView(value: Double(currentStep + 1), total: Double(totalSteps))
                    .padding()

                // Step content
                TabView(selection: $currentStep) {
                    HeadacheStepView(score: $headache)
                        .tag(0)

                    GIStepView(score: $gastrointestinal)
                        .tag(1)

                    FatigueStepView(score: $fatigue)
                        .tag(2)

                    DizzinessStepView(score: $dizziness)
                        .tag(3)

                    VitalsStepView(spo2: $spo2, heartRate: $heartRate, notes: $notes)
                        .tag(4)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut, value: currentStep)

                // Navigation buttons
                navigationButtons
            }
            .navigationTitle("New Evaluation")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }

    private var navigationButtons: some View {
        HStack {
            if currentStep > 0 {
                Button {
                    withAnimation {
                        currentStep -= 1
                    }
                } label: {
                    Label("Back", systemImage: "chevron.left")
                }
                .buttonStyle(.bordered)
            }

            Spacer()

            if currentStep < totalSteps - 1 {
                Button {
                    withAnimation {
                        currentStep += 1
                    }
                } label: {
                    Label("Next", systemImage: "chevron.right")
                        .labelStyle(.titleAndIcon)
                }
                .buttonStyle(.borderedProminent)
            } else {
                Button {
                    saveEvaluation()
                } label: {
                    Label("Save", systemImage: "checkmark")
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding()
    }

    private func saveEvaluation() {
        let lakeLouiseScore = LakeLouiseScore(
            headache: headache,
            gastrointestinal: gastrointestinal,
            fatigue: fatigue,
            dizziness: dizziness
        )

        let vitals = Vitals(spo2: spo2, heartRate: heartRate)

        let evaluation = Evaluation(
            person: person,
            timestamp: Date(),
            vitals: vitals,
            lakeLouiseScore: lakeLouiseScore,
            notes: notes.isEmpty ? nil : notes
        )

        modelContext.insert(evaluation)
        dismiss()
    }
}

// MARK: - Step Views

private struct HeadacheStepView: View {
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

private struct GIStepView: View {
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

private struct FatigueStepView: View {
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

private struct DizzinessStepView: View {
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

private struct VitalsStepView: View {
    @Binding var spo2: Int?
    @Binding var heartRate: Int?
    @Binding var notes: String

    @State private var spo2Text = ""
    @State private var heartRateText = ""

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Text("Enter Vitals (Optional)")
                    .font(.title2)
                    .fontWeight(.semibold)

                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("SpO2 (%)")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        TextField("e.g., 92", text: $spo2Text)
                            .keyboardType(.numberPad)
                            .textFieldStyle(.roundedBorder)
                            .onChange(of: spo2Text) { _, newValue in
                                spo2 = Int(newValue)
                            }
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Heart Rate (bpm)")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        TextField("e.g., 85", text: $heartRateText)
                            .keyboardType(.numberPad)
                            .textFieldStyle(.roundedBorder)
                            .onChange(of: heartRateText) { _, newValue in
                                heartRate = Int(newValue)
                            }
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Notes")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        TextField("Optional notes...", text: $notes, axis: .vertical)
                            .lineLimit(3...6)
                            .textFieldStyle(.roundedBorder)
                    }
                }
            }
            .padding()
        }
    }
}

/// Reusable score option list for LLS questions
private struct ScoreOptionList: View {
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

private struct ScoreOptionButton: View {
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

#Preview {
    NewEvaluationFlow(person: Person(name: "John Smith"))
        .modelContainer(for: [Person.self, Evaluation.self], inMemory: true)
}
