import SwiftUI
import SwiftData

@main
struct AMSEvalApp: App {
    let modelContainer: ModelContainer

    init() {
        do {
            let schema = Schema(versionedSchema: CurrentSchema.self)

            // Disable CloudKit in simulator to avoid entitlement issues during testing
            #if targetEnvironment(simulator)
            let cloudKitDatabase: ModelConfiguration.CloudKitDatabase = .none
            #else
            let cloudKitDatabase: ModelConfiguration.CloudKitDatabase = .automatic
            #endif

            let modelConfiguration = ModelConfiguration(
                schema: schema,
                isStoredInMemoryOnly: false,
                cloudKitDatabase: cloudKitDatabase
            )

            modelContainer = try ModelContainer(
                for: schema,
                migrationPlan: AMSEvalMigrationPlan.self,
                configurations: [modelConfiguration]
            )
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(modelContainer)
    }
}
