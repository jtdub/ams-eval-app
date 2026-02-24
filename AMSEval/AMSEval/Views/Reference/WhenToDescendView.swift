import SwiftUI

/// When to descend decision guide
struct WhenToDescendView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Header
                VStack(alignment: .leading, spacing: 8) {
                    Text("When to Descend")
                        .font(.title)
                        .fontWeight(.bold)

                    Text("Decision framework for altitude illness")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Divider()

                // Key principle
                HStack(spacing: 12) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundStyle(.orange)
                        .font(.title)

                    Text("When in doubt, go down. Descent is always the safest option.")
                        .font(.headline)
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.orange.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 12))

                // Immediate descent required
                DecisionSection(
                    title: "Immediate Descent Required",
                    color: .red,
                    icon: "arrow.down.circle.fill",
                    conditions: [
                        "Lake Louise Score ≥ 10 (Severe AMS)",
                        "Any signs of HACE (ataxia, confusion)",
                        "Any signs of HAPE (breathless at rest, cough with pink froth)",
                        "Symptoms worsening despite rest and treatment",
                        "Loss of consciousness or altered mental status"
                    ]
                )

                // Consider descent
                DecisionSection(
                    title: "Consider Descent",
                    color: .orange,
                    icon: "arrow.down.circle",
                    conditions: [
                        "Moderate AMS (score 6-9) not improving in 24 hours",
                        "Unable to eat or drink",
                        "Persistent vomiting",
                        "Severe headache unresponsive to medication",
                        "SpO2 significantly below expected for altitude"
                    ]
                )

                // Safe to stay
                DecisionSection(
                    title: "Generally Safe to Stay",
                    color: .green,
                    icon: "checkmark.circle",
                    conditions: [
                        "Mild symptoms (score 3-5) improving with rest",
                        "Able to eat, drink, and sleep",
                        "Symptoms respond to simple treatment",
                        "No neurological symptoms"
                    ]
                )

                // How far to descend
                VStack(alignment: .leading, spacing: 12) {
                    Text("How Far to Descend")
                        .font(.headline)

                    VStack(alignment: .leading, spacing: 8) {
                        DescentRow(severity: "Mild AMS", distance: "Stay put or descend 300-500m")
                        DescentRow(severity: "Moderate AMS", distance: "Descend 500-1000m")
                        DescentRow(severity: "Severe AMS/HACE/HAPE", distance: "Descend as far as possible, minimum 1000m")
                    }
                }

                // Important notes
                VStack(alignment: .leading, spacing: 12) {
                    Text("Important Notes")
                        .font(.headline)

                    VStack(alignment: .leading, spacing: 8) {
                        NoteRow(text: "Descend to the last altitude where you felt well")
                        NoteRow(text: "Even a small descent can make a big difference")
                        NoteRow(text: "Don't wait until morning if symptoms are severe - descend at night if necessary")
                        NoteRow(text: "Never send someone down alone if they have significant symptoms")
                        NoteRow(text: "Continue descent until symptoms resolve")
                    }
                }

                // Recovery
                VStack(alignment: .leading, spacing: 12) {
                    Text("After Descent")
                        .font(.headline)

                    Text("After descending and symptoms resolve:")
                        .font(.subheadline)

                    VStack(alignment: .leading, spacing: 8) {
                        RecoveryRow(text: "Rest for at least 24-48 hours")
                        RecoveryRow(text: "Re-ascend slowly if attempting again")
                        RecoveryRow(text: "Consider prophylactic medication for future ascents")
                        RecoveryRow(text: "Seek medical evaluation if symptoms were severe")
                    }
                }

                Spacer(minLength: 32)
            }
            .padding()
        }
        .navigationTitle("When to Descend")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct DecisionSection: View {
    let title: String
    let color: Color
    let icon: String
    let conditions: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .foregroundStyle(color)
                Text(title)
                    .font(.headline)
            }

            VStack(alignment: .leading, spacing: 6) {
                ForEach(conditions, id: \.self) { condition in
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "circle.fill")
                            .font(.system(size: 6))
                            .foregroundStyle(color)
                            .padding(.top, 6)
                        Text(condition)
                            .font(.subheadline)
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

private struct DescentRow: View {
    let severity: String
    let distance: String

    var body: some View {
        HStack(alignment: .top) {
            Text(severity)
                .font(.subheadline)
                .fontWeight(.semibold)
                .frame(width: 120, alignment: .leading)
            Text(distance)
                .font(.subheadline)
        }
    }
}

private struct NoteRow: View {
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "info.circle.fill")
                .foregroundStyle(.blue)
                .font(.caption)
            Text(text)
                .font(.subheadline)
        }
    }
}

private struct RecoveryRow: View {
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "checkmark.circle")
                .foregroundStyle(.green)
                .font(.caption)
            Text(text)
                .font(.subheadline)
        }
    }
}

#Preview {
    NavigationStack {
        WhenToDescendView()
    }
}
