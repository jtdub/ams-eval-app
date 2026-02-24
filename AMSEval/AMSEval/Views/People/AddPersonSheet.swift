import SwiftUI
import SwiftData

/// Sheet for adding a new person
@MainActor
struct AddPersonSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var notes = ""

    var isValid: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Name", text: $name)
                        .textContentType(.name)
                        .autocorrectionDisabled()
                        .accessibilityIdentifier("personNameField")
                } header: {
                    Text("Name")
                } footer: {
                    Text("Required")
                }

                Section {
                    TextField("Notes", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                } header: {
                    Text("Notes")
                } footer: {
                    Text("Optional - allergies, medications, medical history, etc.")
                }
            }
            .navigationTitle("Add Person")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        savePerson()
                    }
                    .disabled(!isValid)
                    .accessibilityIdentifier("savePersonButton")
                }
            }
        }
    }

    private func savePerson() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedNotes = notes.trimmingCharacters(in: .whitespacesAndNewlines)

        let person = Person(
            name: trimmedName,
            notes: trimmedNotes.isEmpty ? nil : trimmedNotes
        )

        modelContext.insert(person)
        dismiss()
    }
}

#Preview {
    AddPersonSheet()
        .modelContainer(for: Person.self, inMemory: true)
}
