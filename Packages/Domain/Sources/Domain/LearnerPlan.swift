import Foundation

public enum Level: String, CaseIterable, Sendable {
    case beginner, intermediate, advanced
}

public enum Goal: String, CaseIterable, Sendable {
    case work, travel, interviews, everydayTalk
}

public enum LearnerPlanError: Error, Equatable {
    case nameTooLong
    case sameLanguages
    case noGoals
}

/// The onboarding answers: who the user is and what they want to learn.
public struct LearnerPlan: Equatable, Sendable {
    public static let maxNameLength = 30

    /// A first name or nickname. Nil when the user skipped it.
    public let name: String?
    public let learningLanguage: Language
    public let ownLanguage: Language
    public let level: Level
    public let goals: Set<Goal>

    public init(name: String?, learningLanguage: Language, ownLanguage: Language, level: Level, goals: Set<Goal>) throws {
        let trimmedName = name?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard trimmedName.count <= Self.maxNameLength else { throw LearnerPlanError.nameTooLong }
        guard learningLanguage != ownLanguage else { throw LearnerPlanError.sameLanguages }
        guard !goals.isEmpty else { throw LearnerPlanError.noGoals }

        self.name = trimmedName.isEmpty ? nil : trimmedName
        self.learningLanguage = learningLanguage
        self.ownLanguage = ownLanguage
        self.level = level
        self.goals = goals
    }
}

/// Saves the learner plan on the server, which is the source of truth, and reads it back.
public protocol LearnerPlanStoring: Sendable {
    func save(_ plan: LearnerPlan) async throws
    /// Nil when the user has not finished onboarding yet.
    func savedPlan() async throws -> LearnerPlan?
    func deletePlan() async throws
}
