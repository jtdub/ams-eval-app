import Foundation
import SwiftData

/// A person being monitored for AMS
@Model
final class Person {
    /// Unique identifier
    var id: UUID = UUID()

    /// Person's name
    var name: String = ""

    /// Optional notes (allergies, medications, medical history, etc.)
    var notes: String?

    /// Date the person was added
    var createdAt: Date = Date()

    /// Date of last modification
    var modifiedAt: Date = Date()

    /// All evaluations for this person (optional for CloudKit compatibility)
    @Relationship(deleteRule: .cascade, inverse: \Evaluation.person)
    var evaluations: [Evaluation]?

    init(
        id: UUID = UUID(),
        name: String,
        notes: String? = nil,
        createdAt: Date = Date(),
        modifiedAt: Date = Date(),
        evaluations: [Evaluation]? = nil
    ) {
        self.id = id
        self.name = name
        self.notes = notes
        self.createdAt = createdAt
        self.modifiedAt = modifiedAt
        self.evaluations = evaluations
    }
}

// MARK: - Computed Properties

extension Person {
    /// Most recent evaluation for this person
    var latestEvaluation: Evaluation? {
        evaluations?.max { $0.timestamp < $1.timestamp }
    }

    /// Evaluations sorted by date (newest first)
    var sortedEvaluations: [Evaluation] {
        (evaluations ?? []).sorted { $0.timestamp > $1.timestamp }
    }

    /// Total number of evaluations
    var evaluationCount: Int {
        evaluations?.count ?? 0
    }

    /// Date of the most recent evaluation
    var lastEvaluationDate: Date? {
        latestEvaluation?.timestamp
    }

    /// Current AMS severity (from most recent evaluation)
    var currentSeverity: AMSSeverity? {
        latestEvaluation?.lakeLouiseScore.severity
    }
}
