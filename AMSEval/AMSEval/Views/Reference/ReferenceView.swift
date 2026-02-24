import SwiftUI

/// Reference tab with educational content about AMS
struct ReferenceView: View {
    var body: some View {
        NavigationStack {
            List {
                Section {
                    NavigationLink {
                        WhatIsAMSView()
                    } label: {
                        ReferenceRow(
                            icon: "mountain.2.fill",
                            title: "What is AMS?",
                            subtitle: "Understanding altitude sickness"
                        )
                    }

                    NavigationLink {
                        LLSGuideView()
                    } label: {
                        ReferenceRow(
                            icon: "list.clipboard.fill",
                            title: "Lake Louise Score Guide",
                            subtitle: "How to assess symptoms"
                        )
                    }

                    NavigationLink {
                        SpO2GuideView()
                    } label: {
                        ReferenceRow(
                            icon: "heart.fill",
                            title: "SpO2 at Altitude",
                            subtitle: "Expected oxygen levels"
                        )
                    }

                    NavigationLink {
                        TreatmentGuideView()
                    } label: {
                        ReferenceRow(
                            icon: "cross.case.fill",
                            title: "Treatment Guidelines",
                            subtitle: "Managing AMS symptoms"
                        )
                    }

                    NavigationLink {
                        WhenToDescendView()
                    } label: {
                        ReferenceRow(
                            icon: "arrow.down.circle.fill",
                            title: "When to Descend",
                            subtitle: "Decision framework"
                        )
                    }

                    NavigationLink {
                        MedicationsView()
                    } label: {
                        ReferenceRow(
                            icon: "pills.fill",
                            title: "Medications Reference",
                            subtitle: "Diamox, Dex, Nifedipine"
                        )
                    }
                }
            }
            .navigationTitle("Reference")
        }
    }
}

/// Row for reference topics
private struct ReferenceRow: View {
    let icon: String
    let title: String
    let subtitle: String

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(Color.accentColor)
                .frame(width: 32)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.headline)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    ReferenceView()
}
