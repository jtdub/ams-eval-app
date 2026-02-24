import Foundation
import SwiftData

/// A person being monitored for AMS
@Model
final class Person {
    /// Unique identifier
    var id: UUID

    /// Person's name
    var name: String

    /// Optional notes (allergies, medications, medical history, etc.)
    var notes: String?

    /// Date the person was added
    var createdAt: Date

    /// Date of last modification
    var modifiedAt: Date

    /// All evaluations for this person
    @Relationship(deleteRule: .cascade, inverse: \Evaluation.person)
    var evaluations: [Evaluation]

    init(
        id: UUID = UUID(),
        name: String,
        notes: String? = nil,
        createdAt: Date = Date(),
        modifiedAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.notes = notes
        self.createdAt = createdAt
        self.modifiedAt = modifiedAt
        self.evaluations = []
    }
}

// MARK: - Computed Properties

extension Person {
    /// Most recent evaluation for this person
    var latestEvaluation: Evaluation? {
        evaluations.sorted { $0.timestamp > $1.timestamp }.first
    }

    /// Evaluations sorted by date (newest first)
    var sortedEvaluations: [Evaluation] {
        evaluations.sorted { $0.timestamp > $1.timestamp }
    }

    /// Total number of evaluations
    var evaluationCount: Int {
        evaluations.count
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
