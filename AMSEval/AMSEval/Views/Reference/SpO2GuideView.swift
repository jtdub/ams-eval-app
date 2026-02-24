import SwiftUI

/// SpO2 at Altitude guide view
struct SpO2GuideView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Header
                VStack(alignment: .leading, spacing: 8) {
                    Text("SpO2 at Altitude")
                        .font(.title)
                        .fontWeight(.bold)

                    Text("Understanding oxygen saturation at elevation")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Divider()

                // What is SpO2
                VStack(alignment: .leading, spacing: 12) {
                    Text("What is SpO2?")
                        .font(.headline)

                    Text("Peripheral oxygen saturation (SpO2) measures the percentage of hemoglobin in blood that is saturated with oxygen. It's measured non-invasively using a pulse oximeter.")
                }

                // Normal values
                VStack(alignment: .leading, spacing: 12) {
                    Text("Normal Values at Sea Level")
                        .font(.headline)

                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                        Text("Healthy adults: 95-100%")
                    }

                    HStack {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundStyle(.orange)
                        Text("Below 90% is generally concerning")
                    }
                }

                // Altitude table
                VStack(alignment: .leading, spacing: 12) {
                    Text("Expected SpO2 at Altitude")
                        .font(.headline)

                    VStack(spacing: 0) {
                        // Header
                        HStack {
                            Text("Altitude")
                                .font(.caption)
                                .fontWeight(.semibold)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            Text("Expected SpO2")
                                .font(.caption)
                                .fontWeight(.semibold)
                                .frame(width: 100, alignment: .trailing)
                        }
                        .padding(.vertical, 8)
                        .padding(.horizontal, 12)
                        .background(Color(.secondarySystemBackground))

                        // Rows
                        ForEach(altitudeData, id: \.altitude) { data in
                            HStack {
                                Text(data.altitude)
                                    .font(.subheadline)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                Text(data.spo2Range)
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                    .frame(width: 100, alignment: .trailing)
                            }
                            .padding(.vertical, 8)
                            .padding(.horizontal, 12)

                            Divider()
                        }
                    }
                    .background(Color(.systemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color(.separator), lineWidth: 0.5)
                    )
                }

                // When to be concerned
                VStack(alignment: .leading, spacing: 12) {
                    Text("When to Be Concerned")
                        .font(.headline)

                    VStack(alignment: .leading, spacing: 8) {
                        ConcernRow(text: "SpO2 significantly below expected range for altitude")
                        ConcernRow(text: "Rapid drop during exertion that doesn't recover")
                        ConcernRow(text: "SpO2 < 75% at any altitude")
                        ConcernRow(text: "Combine with Lake Louise Score for complete picture")
                    }
                }

                // Measurement tips
                VStack(alignment: .leading, spacing: 12) {
                    Text("Measurement Tips")
                        .font(.headline)

                    VStack(alignment: .leading, spacing: 8) {
                        TipItem(text: "Warm hands before measuring")
                        TipItem(text: "Remove nail polish if present")
                        TipItem(text: "Hold still during measurement")
                        TipItem(text: "Take multiple readings")
                        TipItem(text: "Best measured at rest")
                        TipItem(text: "Note if measured after exertion")
                    }
                }

                // Limitations
                VStack(alignment: .leading, spacing: 12) {
                    Text("Limitations")
                        .font(.headline)

                    VStack(alignment: .leading, spacing: 8) {
                        LimitationRow(text: "Pulse oximeters less accurate below 80%")
                        LimitationRow(text: "Cold or poor circulation affects readings")
                        LimitationRow(text: "Motion during measurement affects accuracy")
                        LimitationRow(text: "Individual baseline varies")
                    }
                }

                Spacer(minLength: 32)
            }
            .padding()
        }
        .navigationTitle("SpO2 Guide")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var altitudeData: [(altitude: String, spo2Range: String)] {
        [
            ("Sea level", "95-100%"),
            ("2,000m (6,500ft)", "93-97%"),
            ("2,500m (8,200ft)", "92-96%"),
            ("3,000m (10,000ft)", "90-94%"),
            ("3,500m (11,500ft)", "88-92%"),
            ("4,000m (13,100ft)", "85-90%"),
            ("4,500m (14,800ft)", "80-88%"),
            ("5,000m (16,400ft)", "78-85%"),
            ("5,500m+ (18,000ft+)", "75-85%")
        ]
    }
}

private struct ConcernRow: View {
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "exclamationmark.circle.fill")
                .foregroundStyle(.orange)
                .font(.caption)
            Text(text)
                .font(.subheadline)
        }
    }
}

private struct TipItem: View {
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "checkmark")
                .foregroundStyle(.green)
                .font(.caption)
            Text(text)
                .font(.subheadline)
        }
    }
}

private struct LimitationRow: View {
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

#Preview {
    NavigationStack {
        SpO2GuideView()
    }
}
