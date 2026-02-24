import SwiftUI
import SwiftData

/// Multi-step flow for creating a new evaluation
@MainActor
struct NewEvaluationFlow: View {
    let person: Person
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    // Altitude manager for location detection
    @State private var altitudeManager = AltitudeManager()

    // Location data being collected
    @State private var locationName = ""
    @State private var manualAltitude = ""
    @State private var useManualAltitude = false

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
    private let totalSteps = 7

    /// Computed Lake Louise Score for preview
    private var previewScore: LakeLouiseScore {
        LakeLouiseScore(
            headache: headache,
            gastrointestinal: gastrointestinal,
            fatigue: fatigue,
            dizziness: dizziness
        )
    }

    /// Computed location data for preview
    private var previewLocationData: LocationData? {
        if useManualAltitude, let altitude = Double(manualAltitude) {
            return LocationData(
                altitude: altitude,
                altitudeSource: .manual,
                locationName: locationName.isEmpty ? nil : locationName
            )
        } else if altitudeManager.hasAltitude {
            var locationData = altitudeManager.currentLocationData
            locationData.locationName = locationName.isEmpty ? nil : locationName
            return locationData
        } else if !locationName.isEmpty {
            return LocationData(locationName: locationName)
        }
        return nil
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Progress indicator
                ProgressView(value: Double(currentStep + 1), total: Double(totalSteps))
                    .padding()

                // Step content
                TabView(selection: $currentStep) {
                    LocationStepView(
                        altitudeManager: altitudeManager,
                        locationName: $locationName,
                        manualAltitude: $manualAltitude,
                        useManualAltitude: $useManualAltitude
                    )
                        .tag(0)

                    HeadacheStepView(score: $headache)
                        .tag(1)

                    GIStepView(score: $gastrointestinal)
                        .tag(2)

                    FatigueStepView(score: $fatigue)
                        .tag(3)

                    DizzinessStepView(score: $dizziness)
                        .tag(4)

                    VitalsStepView(spo2: $spo2, heartRate: $heartRate)
                        .tag(5)

                    ResultsStepView(
                        score: previewScore,
                        vitals: Vitals(spo2: spo2, heartRate: heartRate),
                        locationData: previewLocationData,
                        notes: $notes
                    )
                        .tag(6)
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

    @ViewBuilder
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
                .accessibilityIdentifier("backStepButton")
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
                .accessibilityIdentifier("nextStepButton")
            } else {
                Button {
                    saveEvaluation()
                } label: {
                    Label("Save", systemImage: "checkmark")
                }
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier("saveEvaluationButton")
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

        // Build location data
        var location: LocationData?
        if useManualAltitude, let altitude = Double(manualAltitude) {
            location = LocationData(
                altitude: altitude,
                altitudeSource: .manual,
                locationName: locationName.isEmpty ? nil : locationName
            )
        } else if altitudeManager.hasAltitude {
            var locationData = altitudeManager.currentLocationData
            locationData.locationName = locationName.isEmpty ? nil : locationName
            location = locationData
        } else if !locationName.isEmpty {
            location = LocationData(locationName: locationName)
        }

        let evaluation = Evaluation(
            person: person,
            timestamp: Date(),
            location: location,
            vitals: vitals,
            lakeLouiseScore: lakeLouiseScore,
            notes: notes.isEmpty ? nil : notes
        )

        modelContext.insert(evaluation)
        altitudeManager.stopDetection()
        dismiss()
    }
}

#Preview {
    NewEvaluationFlow(person: Person(name: "John Smith"))
        .modelContainer(for: [Person.self, Evaluation.self], inMemory: true)
}
