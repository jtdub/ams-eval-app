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
    private let totalSteps = 6

    /// Computed Lake Louise Score for preview
    private var previewScore: LakeLouiseScore {
        LakeLouiseScore(
            headache: headache,
            gastrointestinal: gastrointestinal,
            fatigue: fatigue,
            dizziness: dizziness
        )
    }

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

                    VitalsStepView(spo2: $spo2, heartRate: $heartRate)
                        .tag(4)

                    ResultsStepView(
                        score: previewScore,
                        vitals: Vitals(spo2: spo2, heartRate: heartRate),
                        notes: $notes
                    )
                        .tag(5)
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

#Preview {
    NewEvaluationFlow(person: Person(name: "John Smith"))
        .modelContainer(for: [Person.self, Evaluation.self], inMemory: true)
}
