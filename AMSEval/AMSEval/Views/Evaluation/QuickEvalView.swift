import SwiftUI
import SwiftData

/// Quick access tab for starting a new evaluation
@MainActor
struct QuickEvalView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Person.name) private var people: [Person]
    @State private var searchText = ""
    @State private var selectedPerson: Person?
    @State private var showingAddPerson = false

    var filteredPeople: [Person] {
        if searchText.isEmpty {
            return people
        }
        return people.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }

    /// People sorted by most recent evaluation first
    var sortedByRecent: [Person] {
        filteredPeople.sorted { person1, person2 in
            let date1 = person1.lastEvaluationDate ?? .distantPast
            let date2 = person2.lastEvaluationDate ?? .distantPast
            return date1 > date2
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if people.isEmpty {
                    emptyState
                } else if filteredPeople.isEmpty {
                    searchEmptyState
                } else {
                    personList
                }
            }
            .navigationTitle("Quick Evaluation")
            .searchable(text: $searchText, prompt: "Search people")
            .sheet(item: $selectedPerson) { person in
                NewEvaluationFlow(person: person)
            }
            .sheet(isPresented: $showingAddPerson) {
                AddPersonSheet()
            }
        }
    }

    @ViewBuilder
    private var emptyState: some View {
        ContentUnavailableView {
            Label("No People", systemImage: "person.2")
        } description: {
            Text("Add someone first to start an evaluation.")
        } actions: {
            Button("Add Person") {
                showingAddPerson = true
            }
            .buttonStyle(.borderedProminent)
        }
    }

    @ViewBuilder
    private var searchEmptyState: some View {
        ContentUnavailableView.search(text: searchText)
    }

    private var personList: some View {
        List {
            // Recently evaluated section
            if !people.filter({ $0.lastEvaluationDate != nil }).isEmpty {
                Section("Recently Evaluated") {
                    ForEach(sortedByRecent.prefix(3)) { person in
                        personButton(person)
                    }
                }
            }

            // All people section
            Section("All People") {
                ForEach(sortedByRecent) { person in
                    personButton(person)
                }
            }
        }
    }

    private func personButton(_ person: Person) -> some View {
        Button {
            selectedPerson = person
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(person.name)
                        .font(.headline)
                        .foregroundStyle(.primary)

                    if let lastEval = person.latestEvaluation {
                        HStack(spacing: 8) {
                            Text("Last: \(lastEval.formattedDate)")
                                .font(.caption)
                                .foregroundStyle(.secondary)

                            AMSSeverityBadge(severity: lastEval.severity)
                        }
                    } else {
                        Text("No evaluations yet")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                Spacer()

                Image(systemName: "plus.circle.fill")
                    .font(.title2)
                    .foregroundStyle(Color.accentColor)
            }
            .padding(.vertical, 4)
        }
    }
}

#Preview {
    QuickEvalView()
        .modelContainer(for: [Person.self, Evaluation.self], inMemory: true)
}
