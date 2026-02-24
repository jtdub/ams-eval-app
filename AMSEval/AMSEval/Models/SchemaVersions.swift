import Foundation
import SwiftData

// MARK: - Current Schema

/// Current schema with Person and Evaluation models
enum CurrentSchema: VersionedSchema {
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
        [CurrentSchema.self]
    }

    static var stages: [MigrationStage] {
        // No migration stages - single schema version
        []
    }
}

// MARK: - Schema Documentation

/*
 Schema Version History:

 V1 (1.0.0) - Current Release
 - Person: id, name, notes, createdAt, modifiedAt, evaluations (relationship)
 - Evaluation: id, person, timestamp, locationData, vitalsData, lakeLouiseScoreData, notes, modifiedAt
 - Composite types stored as JSON Data with computed property accessors
 - Uses @Attribute(.externalStorage) for efficient blob storage

 Note: If upgrading from a pre-release version with NSKeyedArchiver storage,
 delete the app data and reinstall. The JSON storage format is not backwards
 compatible with the old NSKeyedArchiver format.
 */
