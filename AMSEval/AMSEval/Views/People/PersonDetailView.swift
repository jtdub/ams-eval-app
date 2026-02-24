import SwiftUI
import SwiftData

/// Detail view for a person showing info and evaluation history
struct PersonDetailView: View {
    @Bindable var person: Person
    @Environment(\.modelContext) private var modelContext

    @State private var showingEditSheet = false
    @State private var showingNewEvaluation = false
    @State private var showingExportSheet = false

    var body: some View {
        List {
            personInfoSection

            evaluationHistorySection
        }
        .navigationTitle(person.name)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Menu {
                    Button {
                        showingEditSheet = true
                    } label: {
                        Label("Edit", systemImage: "pencil")
                    }

                    Button {
                        showingExportSheet = true
                    } label: {
                        Label("Export PDF", systemImage: "square.and.arrow.up")
                    }
                    .disabled(person.evaluations.isEmpty)
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .sheet(isPresented: $showingEditSheet) {
            EditPersonSheet(person: person)
        }
        .sheet(isPresented: $showingNewEvaluation) {
            NewEvaluationFlow(person: person)
        }
        .sheet(isPresented: $showingExportSheet) {
            // TODO: Export PDF sheet (Phase 4)
            Text("Export PDF - Coming Soon")
        }
        .safeAreaInset(edge: .bottom) {
            newEvaluationButton
        }
    }

    private var personInfoSection: some View {
        Section {
            if let notes = person.notes, !notes.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Label("Notes", systemImage: "note.text")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(notes)
                        .font(.body)
                }
            }

            HStack {
                Label("Added", systemImage: "calendar")
                    .foregroundStyle(.secondary)
                Spacer()
                Text(person.createdAt, style: .date)
            }
            .font(.subheadline)

            if let lastEval = person.lastEvaluationDate {
                HStack {
                    Label("Last Evaluation", systemImage: "clock")
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text(lastEval, style: .relative)
                }
                .font(.subheadline)
            }
        } header: {
            Text("Information")
        }
    }

    private var evaluationHistorySection: some View {
        Section {
            if person.evaluations.isEmpty {
                ContentUnavailableView {
                    Label("No Evaluations", systemImage: "list.clipboard")
                } description: {
                    Text("Start the first evaluation to begin monitoring.")
                }
            } else {
                ForEach(person.sortedEvaluations) { evaluation in
                    NavigationLink(value: evaluation) {
                        EvaluationRowView(evaluation: evaluation)
                    }
                }
                .onDelete(perform: deleteEvaluations)
            }
        } header: {
            HStack {
                Text("Evaluation History")
                Spacer()
                if !person.evaluations.isEmpty {
                    Text("\(person.evaluationCount) total")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .navigationDestination(for: Evaluation.self) { evaluation in
            EvaluationDetailView(evaluation: evaluation)
        }
    }

    private var newEvaluationButton: some View {
        Button {
            showingNewEvaluation = true
        } label: {
            Label("New Evaluation", systemImage: "plus.circle.fill")
                .font(.headline)
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
        .controlSize(.large)
        .padding()
    }

    private func deleteEvaluations(at offsets: IndexSet) {
        let sortedEvaluations = person.sortedEvaluations
        for index in offsets {
            let evaluation = sortedEvaluations[index]
            modelContext.delete(evaluation)
        }
    }
}

#Preview {
    NavigationStack {
        PersonDetailView(person: Person(name: "John Smith", notes: "Takes Diamox prophylactically"))
    }
    .modelContainer(for: [Person.self, Evaluation.self], inMemory: true)
}
