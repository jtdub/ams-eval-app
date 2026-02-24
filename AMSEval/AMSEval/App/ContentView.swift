import SwiftUI

/// Main content view with tab navigation
struct ContentView: View {
    var body: some View {
        TabView {
            PeopleListView()
                .tabItem {
                    Label("People", systemImage: "person.2.fill")
                }

            QuickEvalView()
                .tabItem {
                    Label("Quick Eval", systemImage: "plus.circle.fill")
                }

            ReferenceView()
                .tabItem {
                    Label("Reference", systemImage: "book.fill")
                }

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Person.self, Evaluation.self], inMemory: true)
}
