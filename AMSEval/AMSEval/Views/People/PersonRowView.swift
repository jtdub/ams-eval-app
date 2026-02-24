import SwiftUI

/// Row view for a person in the list
struct PersonRowView: View {
    let person: Person

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(person.name)
                    .font(.headline)

                if let latestEval = person.latestEvaluation {
                    HStack(spacing: 8) {
                        Text(latestEval.formattedDate)
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        AMSSeverityBadge(severity: latestEval.severity)

                        if let spo2 = latestEval.vitals.spo2 {
                            Text("\(spo2)%")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                } else {
                    Text("No evaluations yet")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            if person.evaluationCount > 0 {
                Text("\(person.evaluationCount)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(.fill.tertiary)
                    .clipShape(Capsule())
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    List {
        PersonRowView(person: Person(name: "John Smith"))
    }
    .modelContainer(for: Person.self, inMemory: true)
}
