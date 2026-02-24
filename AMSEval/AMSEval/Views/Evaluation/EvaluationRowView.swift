import SwiftUI

/// Row view for an evaluation in a list
@MainActor
struct EvaluationRowView: View {
    let evaluation: Evaluation

    private var accessibilityLabel: String {
        var label = "\(evaluation.formattedDate) at \(evaluation.formattedTime)"
        label += ", Lake Louise Score \(evaluation.totalScore)"
        label += ", \(evaluation.severity.rawValue)"

        if let spo2 = evaluation.vitals.spo2 {
            label += ", oxygen saturation \(spo2) percent"
        }

        if let altitude = evaluation.location?.formattedAltitude {
            label += ", altitude \(altitude)"
        }

        return label
    }

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    Text(evaluation.formattedDate)
                        .font(.subheadline)
                        .fontWeight(.medium)

                    Text(evaluation.formattedTime)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                HStack(spacing: 12) {
                    // Lake Louise Score
                    HStack(spacing: 4) {
                        Text("LLS:")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text("\(evaluation.totalScore)")
                            .font(.caption)
                            .fontWeight(.semibold)
                    }

                    AMSSeverityBadge(severity: evaluation.severity)

                    // SpO2 if available
                    if let spo2 = evaluation.vitals.spo2 {
                        HStack(spacing: 2) {
                            Image(systemName: "heart.fill")
                                .font(.caption2)
                                .foregroundStyle(AppColors.spo2Color(for: spo2))
                            Text("\(spo2)%")
                                .font(.caption)
                        }
                    }

                    // Altitude if available
                    if let altitude = evaluation.location?.formattedAltitude {
                        HStack(spacing: 2) {
                            Image(systemName: "mountain.2.fill")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                            Text(altitude)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityLabel)
        .accessibilityHint("Double tap to view full evaluation details")
    }
}

#Preview {
    List {
        EvaluationRowView(evaluation: Evaluation(
            vitals: Vitals(spo2: 88, heartRate: 92),
            lakeLouiseScore: LakeLouiseScore(headache: 2, gastrointestinal: 1, fatigue: 1, dizziness: 1),
            notes: "Mild symptoms after breakfast"
        ))
    }
}
