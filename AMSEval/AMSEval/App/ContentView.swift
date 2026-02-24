import SwiftUI

/// Main content view with tab navigation
@MainActor
struct ContentView: View {
    var body: some View {
        TabView {
            PeopleListView()
                .tabItem {
                    Label("People", systemImage: "person.2.fill")
                }
                .accessibilityIdentifier("peopleTab")

            QuickEvalView()
                .tabItem {
                    Label("Quick Eval", systemImage: "plus.circle.fill")
                }
                .accessibilityIdentifier("quickEvalTab")

            ReferenceView()
                .tabItem {
                    Label("Reference", systemImage: "book.fill")
                }
                .accessibilityIdentifier("referenceTab")

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
                .accessibilityIdentifier("settingsTab")
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Person.self, Evaluation.self], inMemory: true)
}
