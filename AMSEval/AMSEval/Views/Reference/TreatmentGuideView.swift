import SwiftUI

/// Treatment guidelines view
struct TreatmentGuideView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Header
                VStack(alignment: .leading, spacing: 8) {
                    Text("Treatment Guidelines")
                        .font(.title)
                        .fontWeight(.bold)

                    Text("Managing AMS based on severity")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Divider()

                // General Principles
                VStack(alignment: .leading, spacing: 12) {
                    Text("General Principles")
                        .font(.headline)

                    VStack(alignment: .leading, spacing: 8) {
                        PrincipleRow(number: 1, text: "Stop ascending when symptoms appear")
                        PrincipleRow(number: 2, text: "Descend if symptoms worsen or don't improve")
                        PrincipleRow(number: 3, text: "Never leave someone with AMS alone")
                        PrincipleRow(number: 4, text: "Assume severe symptoms indicate serious illness")
                    }
                }

                // Treatment by severity
                SeverityTreatmentSection(
                    severity: "No AMS",
                    color: .green,
                    scoreRange: "Score 0-2",
                    actions: [
                        "Continue normal activities",
                        "Stay well hydrated (3-4L/day)",
                        "Monitor for any symptom changes",
                        "Reassess if symptoms develop"
                    ]
                )

                SeverityTreatmentSection(
                    severity: "Mild AMS",
                    color: .yellow,
                    scoreRange: "Score 3-5",
                    actions: [
                        "Do not ascend further",
                        "Rest at current altitude",
                        "Hydrate well (3-4L/day)",
                        "Use mild analgesics for headache if needed",
                        "Reassess every 4-6 hours",
                        "Can continue if symptoms resolve"
                    ]
                )

                SeverityTreatmentSection(
                    severity: "Moderate AMS",
                    color: .orange,
                    scoreRange: "Score 6-9",
                    actions: [
                        "Stop all ascent immediately",
                        "Consider descent (300-1000m)",
                        "Rest is mandatory",
                        "Use supplemental oxygen if available",
                        "Consider acetazolamide",
                        "Descend if no improvement in 24 hours",
                        "Do not sleep at higher altitude"
                    ]
                )

                SeverityTreatmentSection(
                    severity: "Severe AMS",
                    color: .red,
                    scoreRange: "Score 10-12",
                    isEmergency: true,
                    actions: [
                        "IMMEDIATE DESCENT REQUIRED",
                        "Descend minimum 500-1000m",
                        "Use supplemental oxygen if available (2-4 L/min)",
                        "Use portable hyperbaric chamber if available",
                        "Consider dexamethasone",
                        "Arrange medical evacuation if descent impossible",
                        "This is a medical emergency"
                    ]
                )

                // HACE Warning
                WarningSection(
                    title: "HACE Warning Signs",
                    subtitle: "High Altitude Cerebral Edema",
                    symptoms: [
                        "Ataxia (loss of coordination)",
                        "Altered mental status",
                        "Severe headache unresponsive to medication"
                    ],
                    action: "Requires immediate descent and medical care"
                )

                // HAPE Warning
                WarningSection(
                    title: "HAPE Warning Signs",
                    subtitle: "High Altitude Pulmonary Edema",
                    symptoms: [
                        "Shortness of breath at rest",
                        "Persistent cough (may be productive with pink froth)",
                        "Extreme fatigue",
                        "Cyanosis (blue lips/fingernails)"
                    ],
                    action: "Requires immediate descent and medical care"
                )

                // Disclaimer
                DisclaimerBox()

                Spacer(minLength: 32)
            }
            .padding()
        }
        .navigationTitle("Treatment")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct PrincipleRow: View {
    let number: Int
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Text("\(number)")
                .font(.caption)
                .fontWeight(.bold)
                .foregroundStyle(.white)
                .frame(width: 20, height: 20)
                .background(Color.accentColor)
                .clipShape(Circle())
            Text(text)
                .font(.subheadline)
        }
    }
}

private struct SeverityTreatmentSection: View {
    let severity: String
    let color: Color
    let scoreRange: String
    var isEmergency: Bool = false
    let actions: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Circle()
                    .fill(color)
                    .frame(width: 12, height: 12)
                Text(severity)
                    .font(.headline)
                Text(scoreRange)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            VStack(alignment: .leading, spacing: 6) {
                ForEach(actions, id: \.self) { action in
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: isEmergency ? "exclamationmark.triangle.fill" : "arrow.right.circle.fill")
                            .foregroundStyle(isEmergency ? .red : color)
                            .font(.caption)
                        Text(action)
                            .font(.subheadline)
                            .fontWeight(action.hasPrefix("IMMEDIATE") ? .bold : .regular)
                    }
                }
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(color.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
    }
}

private struct WarningSection: View {
    let title: String
    let subtitle: String
    let symptoms: [String]
    let action: String

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(.red)
                VStack(alignment: .leading) {
                    Text(title)
                        .font(.headline)
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            VStack(alignment: .leading, spacing: 6) {
                ForEach(symptoms, id: \.self) { symptom in
                    HStack(alignment: .top, spacing: 8) {
                        Text("•")
                            .foregroundStyle(.red)
                        Text(symptom)
                            .font(.subheadline)
                    }
                }

                Divider()

                Text(action)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(.red)
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.red.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
    }
}

private struct DisclaimerBox: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Disclaimer")
                .font(.caption)
                .fontWeight(.semibold)

            Text("This information is for educational purposes only. Seek professional medical advice for any serious symptoms.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

#Preview {
    NavigationStack {
        TreatmentGuideView()
    }
}
