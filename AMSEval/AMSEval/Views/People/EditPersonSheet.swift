import SwiftUI
import SwiftData

/// Sheet for editing an existing person
struct EditPersonSheet: View {
    @Bindable var person: Person
    @Environment(\.dismiss) private var dismiss

    @State private var name: String
    @State private var notes: String

    var isValid: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    init(person: Person) {
        self.person = person
        _name = State(initialValue: person.name)
        _notes = State(initialValue: person.notes ?? "")
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Name", text: $name)
                        .textContentType(.name)
                        .autocorrectionDisabled()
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
            .navigationTitle("Edit Person")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveChanges()
                    }
                    .disabled(!isValid)
                }
            }
        }
    }

    private func saveChanges() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedNotes = notes.trimmingCharacters(in: .whitespacesAndNewlines)

        person.name = trimmedName
        person.notes = trimmedNotes.isEmpty ? nil : trimmedNotes
        person.modifiedAt = Date()

        dismiss()
    }
}

#Preview {
    EditPersonSheet(person: Person(name: "John Smith", notes: "Some notes"))
        .modelContainer(for: Person.self, inMemory: true)
}
