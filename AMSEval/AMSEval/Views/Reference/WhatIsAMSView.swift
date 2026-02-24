import SwiftUI

/// Educational content about Acute Mountain Sickness
struct WhatIsAMSView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Header
                VStack(alignment: .leading, spacing: 8) {
                    Text("What is Acute Mountain Sickness?")
                        .font(.title)
                        .fontWeight(.bold)

                    Text("Understanding altitude-related illness")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Divider()

                // Definition
                SectionContent(title: "Definition") {
                    Text("Acute Mountain Sickness (AMS) is a condition that can occur when ascending to high altitude too quickly. It results from the body's response to reduced oxygen levels and lower air pressure at elevation.")
                }

                // Causes
                SectionContent(title: "Causes") {
                    VStack(alignment: .leading, spacing: 8) {
                        BulletPoint("Rapid ascent to altitude")
                        BulletPoint("Inadequate acclimatization time")
                        BulletPoint("Individual susceptibility")
                        BulletPoint("Physical exertion at altitude")
                        BulletPoint("Dehydration")
                    }
                }

                // Risk Factors
                SectionContent(title: "Who is at Risk?") {
                    Text("Anyone ascending above 2,500m (8,200ft) is at risk. Risk increases with:")
                        .padding(.bottom, 4)

                    VStack(alignment: .leading, spacing: 8) {
                        BulletPoint("Faster ascent rate")
                        BulletPoint("Higher sleeping altitude")
                        BulletPoint("Previous AMS history")
                        BulletPoint("Physical exertion")
                        BulletPoint("Dehydration")
                        BulletPoint("Respiratory infections")
                    }
                }

                // Timeline
                SectionContent(title: "Timeline") {
                    VStack(alignment: .leading, spacing: 8) {
                        TimelineItem(time: "6-12 hours", event: "Symptoms typically begin after arrival at altitude")
                        TimelineItem(time: "24-72 hours", event: "Symptoms peak")
                        TimelineItem(time: "3-5 days", event: "Symptoms resolve with acclimatization or descent")
                    }
                }

                // Prevention
                SectionContent(title: "Prevention") {
                    VStack(alignment: .leading, spacing: 8) {
                        BulletPoint("Gradual ascent (300-500m sleeping altitude gain per day above 3,000m)")
                        BulletPoint("Schedule rest days for acclimatization")
                        BulletPoint("Stay well hydrated (3-4 liters per day)")
                        BulletPoint("Avoid alcohol, especially in first few days")
                        BulletPoint("Avoid sleeping pills")
                        BulletPoint("Consider prophylactic medication for rapid ascents (consult physician)")
                    }
                }

                // Warning
                WarningBox(
                    title: "Important",
                    message: "AMS can progress to life-threatening conditions (HACE, HAPE). Never ignore symptoms. When in doubt, descend."
                )

                Spacer(minLength: 32)
            }
            .padding()
        }
        .navigationTitle("What is AMS?")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Helper Views

private struct SectionContent<Content: View>: View {
    let title: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
            content()
        }
    }
}

private struct BulletPoint: View {
    let text: String

    init(_ text: String) {
        self.text = text
    }

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Text("•")
                .foregroundStyle(.secondary)
            Text(text)
        }
    }
}

private struct TimelineItem: View {
    let time: String
    let event: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Text(time)
                .font(.subheadline)
                .fontWeight(.semibold)
                .frame(width: 80, alignment: .leading)
            Text(event)
                .font(.subheadline)
        }
    }
}

private struct WarningBox: View {
    let title: String
    let message: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)
                .font(.title2)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                Text(message)
                    .font(.subheadline)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.orange.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

#Preview {
    NavigationStack {
        WhatIsAMSView()
    }
}
