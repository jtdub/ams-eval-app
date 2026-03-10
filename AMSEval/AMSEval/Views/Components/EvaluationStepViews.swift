import SwiftUI

// MARK: - Score Option Components

/// Reusable score option list for LLS questions
@MainActor
struct ScoreOptionList: View {
    @Binding var score: Int
    let descriptions: [Int: String]
    var identifierPrefix: String = "score"

    var body: some View {
        VStack(spacing: 12) {
            ForEach(0..<4) { value in
                ScoreOptionButton(
                    value: value,
                    description: descriptions[value] ?? "",
                    isSelected: score == value,
                    identifierPrefix: identifierPrefix
                ) {
                    score = value
                }
            }
        }
    }
}

@MainActor
struct ScoreOptionButton: View {
    let value: Int
    let description: String
    let isSelected: Bool
    var identifierPrefix: String = "score"
    let action: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var verticalPadding: CGFloat {
        dynamicTypeSize.isAccessibilitySize ? 20 : 16
    }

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
            .padding(.horizontal)
            .padding(.vertical, verticalPadding)
            .frame(maxWidth: .infinity)
            .background(isSelected ? Color.accentColor : Color(.secondarySystemBackground))
            .foregroundStyle(isSelected ? .white : .primary)
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Score \(value): \(description)")
        .accessibilityValue(isSelected ? "Selected" : "Not selected")
        .accessibilityHint("Double tap to select this score")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityIdentifier("\(identifierPrefix)_\(value)")
    }
}

// MARK: - LLS Step Views

@MainActor
struct HeadacheStepView: View {
    @Binding var score: Int

    var body: some View {
        VStack(spacing: 24) {
            Text("Do you have a headache?")
                .font(.title2)
                .fontWeight(.semibold)
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)

            Text("Headache is required for AMS diagnosis")
                .font(.caption)
                .foregroundStyle(.secondary)

            ScoreOptionList(
                score: $score,
                descriptions: LakeLouiseScore.headacheDescriptions,
                identifierPrefix: "headache"
            )
        }
        .padding()
    }
}

@MainActor
struct GIStepView: View {
    @Binding var score: Int

    var body: some View {
        VStack(spacing: 24) {
            Text("Do you have any gastrointestinal symptoms?")
                .font(.title2)
                .fontWeight(.semibold)
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)

            ScoreOptionList(
                score: $score,
                descriptions: LakeLouiseScore.gastrointestinalDescriptions,
                identifierPrefix: "gi"
            )
        }
        .padding()
    }
}

@MainActor
struct FatigueStepView: View {
    @Binding var score: Int

    var body: some View {
        VStack(spacing: 24) {
            Text("How fatigued or weak do you feel?")
                .font(.title2)
                .fontWeight(.semibold)
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)

            ScoreOptionList(
                score: $score,
                descriptions: LakeLouiseScore.fatigueDescriptions,
                identifierPrefix: "fatigue"
            )
        }
        .padding()
    }
}

@MainActor
struct DizzinessStepView: View {
    @Binding var score: Int

    var body: some View {
        VStack(spacing: 24) {
            Text("Do you feel dizzy or lightheaded?")
                .font(.title2)
                .fontWeight(.semibold)
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)

            ScoreOptionList(
                score: $score,
                descriptions: LakeLouiseScore.dizzinessDescriptions,
                identifierPrefix: "dizziness"
            )
        }
        .padding()
    }
}

// MARK: - Vitals Step View

@MainActor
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
                    .accessibilityAddTraits(.isHeader)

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
                                .accessibilityLabel("Oxygen saturation percentage")
                                .accessibilityHint("Enter a value between 0 and 100")
                                .accessibilityIdentifier("spo2Field")
                            Text("%")
                                .foregroundStyle(.secondary)
                        }
                        if let error = spo2Error {
                            Text(error)
                                .font(.caption)
                                .foregroundStyle(.red)
                                .accessibilityLabel("Error: \(error)")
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
                                .accessibilityLabel("Heart rate in beats per minute")
                                .accessibilityHint("Enter a value between 30 and 250")
                                .accessibilityIdentifier("heartRateField")
                            Text("bpm")
                                .foregroundStyle(.secondary)
                        }
                        if let error = heartRateError {
                            Text(error)
                                .font(.caption)
                                .foregroundStyle(.red)
                                .accessibilityLabel("Error: \(error)")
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
                .accessibilityElement(children: .combine)
                .accessibilityLabel("Measurement tips: Warm hands before measuring SpO2. Rest for 2 minutes before taking readings. Remove nail polish for accurate SpO2.")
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
            spo2Error = String(localized: "Enter a valid number")
            spo2 = nil
            return
        }

        if intValue < 0 || intValue > 100 {
            spo2Error = String(localized: "Must be between 0 and 100")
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
            heartRateError = String(localized: "Enter a valid number")
            heartRate = nil
            return
        }

        if intValue < 30 || intValue > 250 {
            heartRateError = String(localized: "Must be between 30 and 250")
            heartRate = nil
        } else {
            heartRateError = nil
            heartRate = intValue
        }
    }
}
