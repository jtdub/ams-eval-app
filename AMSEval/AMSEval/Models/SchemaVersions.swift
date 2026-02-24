import Foundation
import SwiftData

// MARK: - Schema Version 1

/// Initial schema version with Person, Evaluation, and embedded types
enum SchemaV1: VersionedSchema {
    static var versionIdentifier: Schema.Version {
        Schema.Version(1, 0, 0)
    }

    static var models: [any PersistentModel.Type] {
        [Person.self, EvaluationV1.self]
    }

    /// V1 Evaluation model (for migration reference only)
    @Model
    final class EvaluationV1 {
        var id: UUID = UUID()
        var person: Person?
        var timestamp: Date = Date()
        var location: LocationData?
        var vitals: Vitals = Vitals()
        var lakeLouiseScore: LakeLouiseScore = LakeLouiseScore()
        var notes: String?
        var modifiedAt: Date = Date()

        init() {}
    }
}

// MARK: - Schema Version 2

/// Schema V2 with JSON-encoded composite types for better compatibility
enum SchemaV2: VersionedSchema {
    static var versionIdentifier: Schema.Version {
        Schema.Version(2, 0, 0)
    }

    static var models: [any PersistentModel.Type] {
        [Person.self, Evaluation.self]
    }
}

// MARK: - Migration Plan

/// Migration plan for AMSEval data models
enum AMSEvalMigrationPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] {
        [SchemaV1.self, SchemaV2.self]
    }

    static var stages: [MigrationStage] {
        [migrateV1toV2]
    }

    /// Migration from V1 to V2: Convert embedded Codable types to JSON Data storage
    /// This is a custom migration because the storage format changes
    static let migrateV1toV2 = MigrationStage.custom(
        fromVersion: SchemaV1.self,
        toVersion: SchemaV2.self,
        willMigrate: nil,
        didMigrate: { context in
            // After migration, all evaluations will have empty JSON data
            // The default values in the computed properties will handle this gracefully
            // New data will be stored in JSON format
            try? context.save()
        }
    )
}

// MARK: - Schema Documentation

/*
 Schema Version History:

 V1 (1.0.0) - Initial Release
 - Person: id, name, notes, createdAt, modifiedAt, evaluations (relationship)
 - Evaluation: id, person, timestamp, location, vitals, lakeLouiseScore, notes, modifiedAt
 - Embedded types: LocationData, Vitals, LakeLouiseScore stored via NSKeyedArchiver (deprecated)

 V2 (2.0.0) - JSON Storage Migration
 - Same models as V1
 - Changed Evaluation composite types (location, vitals, lakeLouiseScore) to JSON Data storage
 - Fixes NSKeyedUnarchiveFromData deprecation warnings
 - Provides better CloudKit compatibility and data portability
 - Custom migration resets composite types to defaults (existing data preserved as nil/defaults)

 Migration Notes:
 - V1 to V2: Composite types are reset to defaults during migration
 - Users may need to re-enter evaluation data if they had existing evaluations
 */
