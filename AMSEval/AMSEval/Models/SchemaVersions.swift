import Foundation
import SwiftData

// MARK: - Schema Version 1

/// Initial schema version with Person, Evaluation, and embedded types
enum SchemaV1: VersionedSchema {
    static var versionIdentifier: Schema.Version {
        Schema.Version(1, 0, 0)
    }

    static var models: [any PersistentModel.Type] {
        [Person.self, Evaluation.self]
    }
}

// MARK: - Migration Plan

/// Migration plan for AMSEval data models
enum AMSEvalMigrationPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] {
        [SchemaV1.self]
    }

    static var stages: [MigrationStage] {
        // No migration stages needed yet - only one schema version
        []
    }
}

// MARK: - Schema Documentation

/*
 Schema Version History:

 V1 (1.0.0) - Initial Release
 - Person: id, name, notes, createdAt, modifiedAt, evaluations (relationship)
 - Evaluation: id, person, timestamp, location, vitals, lakeLouiseScore, notes, modifiedAt
 - Embedded types: LocationData, Vitals, LakeLouiseScore (all Codable)

 Future Migration Notes:
 - When adding new properties to models, add default values for lightweight migration
 - When changing embedded Codable types, may need custom migration
 - When renaming properties, use @Attribute(originalName:) macro

 Example for V2 migration:
 ```
 static let migrateV1toV2 = MigrationStage.lightweight(
     fromVersion: SchemaV1.self,
     toVersion: SchemaV2.self
 )

 // For custom migrations:
 static let migrateV1toV2 = MigrationStage.custom(
     fromVersion: SchemaV1.self,
     toVersion: SchemaV2.self,
     willMigrate: { context in
         // Pre-migration logic
     },
     didMigrate: { context in
         // Post-migration logic
     }
 )
 ```
 */
