import Domain
import Foundation
import Observation

/// The 5 numbered steps after the Welcome screen. The raw value is the step's number on the progress bar.
public enum OnboardingStep: Int, CaseIterable, Hashable, Sendable {
    case name = 1, learningLanguage, ownLanguage, level, goals
}

/// The answers the user gives during onboarding.
@MainActor
@Observable
public final class OnboardingViewModel {
    public var name = ""
    public private(set) var learningLanguage: Language?
    public var ownLanguage: Language?
    public var level: Level?
    public private(set) var goals: Set<Goal> = []
    public private(set) var isSaving = false
    public private(set) var didFailToSave = false

    private let planStore: any LearnerPlanStoring

    public init(planStore: any LearnerPlanStoring) {
        self.planStore = planStore
    }

    public func canContinue(from step: OnboardingStep) -> Bool {
        switch step {
        case .name:
            let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
            return !trimmedName.isEmpty && trimmedName.count <= LearnerPlan.maxNameLength
        case .learningLanguage: return learningLanguage != nil
        case .ownLanguage: return ownLanguage != nil
        case .level: return level != nil
        case .goals: return !goals.isEmpty && !isSaving
        }
    }

    /// A user can't learn the language they already speak, so the same pick clears the own language.
    public func pickLearningLanguage(_ language: Language) {
        learningLanguage = language
        if ownLanguage == language { ownLanguage = nil }
    }

    public func toggle(_ goal: Goal) {
        if goals.contains(goal) {
            goals.remove(goal)
        } else {
            goals.insert(goal)
        }
    }

    public func skipName() {
        name = ""
    }

    /// Saves the answers on the server. Returns the saved plan, or nil when saving failed.
    public func save() async -> LearnerPlan? {
        guard let learningLanguage, let ownLanguage, let level else { return nil }
        isSaving = true
        defer { isSaving = false }
        do {
            let plan = try LearnerPlan(name: name, learningLanguage: learningLanguage, ownLanguage: ownLanguage, level: level, goals: goals)
            try await planStore.save(plan)
            didFailToSave = false
            return plan
        } catch {
            didFailToSave = true
            return nil
        }
    }
}
