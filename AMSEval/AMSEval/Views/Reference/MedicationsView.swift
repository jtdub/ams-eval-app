import SwiftUI

/// Medications reference view
struct MedicationsView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Header
                VStack(alignment: .leading, spacing: 8) {
                    Text("Medications Reference")
                        .font(.title)
                        .fontWeight(.bold)

                    Text("Common medications for altitude illness")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                // Important disclaimer
                DisclaimerBanner()

                Divider()

                // Acetazolamide
                MedicationSection(
                    name: "Acetazolamide (Diamox)",
                    use: "Prevention and treatment of mild-moderate AMS",
                    mechanism: "Carbonic anhydrase inhibitor that causes metabolic acidosis, stimulating breathing and improving oxygenation.",
                    dosing: [
                        "Prevention: 125-250mg twice daily",
                        "Start 1 day before ascent, continue for 2 days at max altitude",
                        "Treatment: 250mg twice daily"
                    ],
                    sideEffects: [
                        "Tingling in fingers/toes (common, harmless)",
                        "Increased urination",
                        "Altered taste (carbonated drinks taste flat)",
                        "Rarely: allergic reaction"
                    ],
                    contraindications: [
                        "Sulfonamide allergy",
                        "Severe liver/kidney disease"
                    ]
                )

                // Dexamethasone
                MedicationSection(
                    name: "Dexamethasone",
                    use: "Treatment of moderate-severe AMS, HACE",
                    mechanism: "Corticosteroid that reduces brain swelling.",
                    dosing: [
                        "4mg every 6 hours",
                        "Used for treatment, not prevention",
                        "Short-term use only"
                    ],
                    sideEffects: [
                        "Mood changes",
                        "Increased blood sugar",
                        "Sleep disturbance"
                    ],
                    notes: [
                        "Does not aid acclimatization",
                        "Masks symptoms - must still descend",
                        "Rebound possible when stopped"
                    ]
                )

                // Nifedipine
                MedicationSection(
                    name: "Nifedipine",
                    use: "Prevention and treatment of HAPE",
                    mechanism: "Calcium channel blocker that reduces pulmonary artery pressure.",
                    dosing: [
                        "20-30mg extended-release every 12 hours"
                    ],
                    sideEffects: [
                        "Low blood pressure",
                        "Headache",
                        "Flushing"
                    ],
                    notes: [
                        "Not for AMS - specifically for HAPE",
                        "Requires medical supervision"
                    ]
                )

                // Ibuprofen
                MedicationSection(
                    name: "Ibuprofen",
                    use: "Headache relief, may help prevent AMS",
                    mechanism: "Non-steroidal anti-inflammatory drug (NSAID).",
                    dosing: [
                        "400-600mg every 6-8 hours as needed",
                        "Some evidence for AMS prevention at 600mg three times daily"
                    ],
                    sideEffects: [
                        "GI upset",
                        "Kidney stress if dehydrated"
                    ],
                    notes: [
                        "Take with food",
                        "Stay well hydrated",
                        "Avoid if kidney concerns"
                    ]
                )

                // Final disclaimer
                VStack(alignment: .leading, spacing: 8) {
                    Text("Important")
                        .font(.caption)
                        .fontWeight(.semibold)

                    Text("Always consult a physician before taking any medication. Dosages shown are for reference only and should be prescribed by a qualified healthcare provider based on individual circumstances.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 8))

                Spacer(minLength: 32)
            }
            .padding()
        }
        .navigationTitle("Medications")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct DisclaimerBanner: View {
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)
                .font(.title2)

            VStack(alignment: .leading, spacing: 4) {
                Text("Medical Disclaimer")
                    .font(.headline)
                Text("This information is for reference only. Consult a physician before taking any medication.")
                    .font(.caption)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.orange.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

private struct MedicationSection: View {
    let name: String
    let use: String
    let mechanism: String
    let dosing: [String]
    var sideEffects: [String] = []
    var contraindications: [String] = []
    var notes: [String] = []

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(name)
                .font(.headline)

            VStack(alignment: .leading, spacing: 8) {
                // Use
                InfoRow(label: "Use", value: use)

                // Mechanism
                InfoRow(label: "How it works", value: mechanism)

                // Dosing
                VStack(alignment: .leading, spacing: 4) {
                    Text("Typical Dosing")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    ForEach(dosing, id: \.self) { dose in
                        Text("• \(dose)")
                            .font(.subheadline)
                    }
                }

                // Side Effects
                if !sideEffects.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Side Effects")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        ForEach(sideEffects, id: \.self) { effect in
                            Text("• \(effect)")
                                .font(.subheadline)
                        }
                    }
                }

                // Contraindications
                if !contraindications.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Contraindications")
                            .font(.caption)
                            .foregroundStyle(.red)
                        ForEach(contraindications, id: \.self) { contra in
                            Text("• \(contra)")
                                .font(.subheadline)
                        }
                    }
                }

                // Notes
                if !notes.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Important Notes")
                            .font(.caption)
                            .foregroundStyle(.orange)
                        ForEach(notes, id: \.self) { note in
                            Text("• \(note)")
                                .font(.subheadline)
                        }
                    }
                }
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(.secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
    }
}

private struct InfoRow: View {
    let label: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.subheadline)
        }
    }
}

#Preview {
    NavigationStack {
        MedicationsView()
    }
}
