import SwiftUI
import SwiftData

/// List of all people being monitored
@MainActor
struct PeopleListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Person.name) private var people: [Person]
    @State private var searchText = ""
    @State private var showingAddPerson = false
    @State private var personToDelete: Person?
    @State private var showingDeleteConfirmation = false

    var filteredPeople: [Person] {
        if searchText.isEmpty {
            return people
        }
        return people.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        NavigationStack {
            Group {
                if people.isEmpty {
                    emptyState
                } else if filteredPeople.isEmpty {
                    searchEmptyState
                } else {
                    peopleList
                }
            }
            .navigationTitle("People")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingAddPerson = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("Add person")
                    .accessibilityIdentifier("addPersonButton")
                }
            }
            .searchable(text: $searchText, prompt: "Search people")
            .sheet(isPresented: $showingAddPerson) {
                AddPersonSheet()
            }
            .confirmationDialog(
                "Delete \(personToDelete?.name ?? "Person")?",
                isPresented: $showingDeleteConfirmation,
                titleVisibility: .visible
            ) {
                Button("Delete", role: .destructive) {
                    if let person = personToDelete {
                        modelContext.delete(person)
                    }
                    personToDelete = nil
                }
                Button("Cancel", role: .cancel) {
                    personToDelete = nil
                }
            } message: {
                Text("This will delete all evaluations for this person. This action cannot be undone.")
            }
        }
    }

    @ViewBuilder
    private var emptyState: some View {
        ContentUnavailableView {
            Label("No People", systemImage: "person.2")
        } description: {
            Text("Add someone to start monitoring for AMS.")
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

    @ViewBuilder
    private var peopleList: some View {
        List {
            ForEach(filteredPeople) { person in
                NavigationLink(value: person) {
                    PersonRowView(person: person)
                }
                .accessibilityIdentifier("personRow_\(person.id)")
            }
            .onDelete(perform: deletePeople)
        }
        .accessibilityIdentifier("peopleList")
        .navigationDestination(for: Person.self) { person in
            PersonDetailView(person: person)
        }
    }

    private func deletePeople(at offsets: IndexSet) {
        guard let index = offsets.first else { return }
        personToDelete = filteredPeople[index]
        showingDeleteConfirmation = true
    }
}

#Preview {
    PeopleListView()
        .modelContainer(for: [Person.self, Evaluation.self], inMemory: true)
}
