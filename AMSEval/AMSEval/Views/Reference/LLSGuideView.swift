import SwiftUI

/// Lake Louise Score Guide view
struct LLSGuideView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Header
                VStack(alignment: .leading, spacing: 8) {
                    Text("Lake Louise Score Guide")
                        .font(.title)
                        .fontWeight(.bold)

                    Text("2018 Consensus Scoring System")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Divider()

                // Overview
                Text("The Lake Louise Score (LLS) is the standard tool for diagnosing Acute Mountain Sickness. It was developed by consensus in 1991 and updated in 2018.")
                    .font(.body)

                // Symptoms
                Group {
                    SymptomSection(
                        title: "Headache",
                        subtitle: "Required for AMS diagnosis",
                        isRequired: true,
                        scores: [
                            (0, "No headache"),
                            (1, "Mild headache"),
                            (2, "Moderate headache"),
                            (3, "Severe headache, incapacitating")
                        ]
                    )

                    SymptomSection(
                        title: "Gastrointestinal Symptoms",
                        scores: [
                            (0, "No GI symptoms"),
                            (1, "Poor appetite or mild nausea"),
                            (2, "Moderate nausea or vomiting"),
                            (3, "Severe nausea and vomiting, incapacitating")
                        ]
                    )

                    SymptomSection(
                        title: "Fatigue/Weakness",
                        scores: [
                            (0, "Not tired or weak"),
                            (1, "Mild fatigue/weakness"),
                            (2, "Moderate fatigue/weakness"),
                            (3, "Severe fatigue/weakness, incapacitating")
                        ]
                    )

                    SymptomSection(
                        title: "Dizziness/Lightheadedness",
                        scores: [
                            (0, "No dizziness"),
                            (1, "Mild dizziness"),
                            (2, "Moderate dizziness"),
                            (3, "Severe dizziness, incapacitating")
                        ]
                    )
                }

                // Diagnosis
                VStack(alignment: .leading, spacing: 12) {
                    Text("Diagnosis Criteria")
                        .font(.headline)

                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                        VStack(alignment: .leading) {
                            Text("AMS Diagnosis requires:")
                                .fontWeight(.semibold)
                            Text("Headache score ≥ 1 AND Total score ≥ 3")
                        }
                    }
                }

                // Severity
                VStack(alignment: .leading, spacing: 12) {
                    Text("Severity Classification")
                        .font(.headline)

                    SeverityRow(range: "0-2", severity: "No AMS", color: .green)
                    SeverityRow(range: "3-5", severity: "Mild AMS", color: .yellow)
                    SeverityRow(range: "6-9", severity: "Moderate AMS", color: .orange)
                    SeverityRow(range: "10-12", severity: "Severe AMS", color: .red)
                }

                // Tips
                VStack(alignment: .leading, spacing: 12) {
                    Text("Assessment Tips")
                        .font(.headline)

                    VStack(alignment: .leading, spacing: 8) {
                        TipRow(text: "Assess at the same time each day for consistency")
                        TipRow(text: "Ask about worst symptoms in the past 6-12 hours")
                        TipRow(text: "Distinguish altitude symptoms from other causes (dehydration, exertion, illness)")
                        TipRow(text: "Record symptoms before taking any medications")
                    }
                }

                Spacer(minLength: 32)
            }
            .padding()
        }
        .navigationTitle("LLS Guide")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct SymptomSection: View {
    let title: String
    var subtitle: String? = nil
    var isRequired: Bool = false
    let scores: [(Int, String)]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(title)
                    .font(.headline)
                if isRequired {
                    Text("REQUIRED")
                        .font(.caption2)
                        .fontWeight(.bold)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(.red)
                        .clipShape(Capsule())
                }
            }

            if let subtitle = subtitle {
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            VStack(spacing: 4) {
                ForEach(scores, id: \.0) { score, description in
                    HStack {
                        Text("\(score)")
                            .font(.headline)
                            .frame(width: 24)
                        Text(description)
                            .font(.subheadline)
                        Spacer()
                    }
                    .padding(.vertical, 4)
                }
            }
            .padding()
            .background(Color(.secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
    }
}

private struct SeverityRow: View {
    let range: String
    let severity: String
    let color: Color

    var body: some View {
        HStack {
            Circle()
                .fill(color)
                .frame(width: 12, height: 12)
            Text(range)
                .font(.subheadline)
                .fontWeight(.semibold)
                .frame(width: 50, alignment: .leading)
            Text(severity)
                .font(.subheadline)
        }
    }
}

private struct TipRow: View {
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "lightbulb.fill")
                .foregroundStyle(.yellow)
                .font(.caption)
            Text(text)
                .font(.subheadline)
        }
    }
}

#Preview {
    NavigationStack {
        LLSGuideView()
    }
}
