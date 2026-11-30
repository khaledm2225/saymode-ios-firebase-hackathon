import Domain

/// Stands in for the server. It keeps the plan it was asked to save.
@MainActor
final class LearnerPlanStoreSpy: LearnerPlanStoring {
    var storedPlan: LearnerPlan?
    var failure: Error?
    private(set) var savedPlans: [LearnerPlan] = []

    func save(_ plan: LearnerPlan) async throws {
        if let failure { throw failure }
        savedPlans.append(plan)
        storedPlan = plan
    }

    func savedPlan() async throws -> LearnerPlan? {
        if let failure { throw failure }
        return storedPlan
    }

    func deletePlan() async throws {
        if let failure { throw failure }
        storedPlan = nil
    }
}

struct SampleError: Error, Equatable {}

extension LearnerPlan {
    static let sample = try! LearnerPlan(
        name: "Sarah", learningLanguage: .spanish, ownLanguage: .english, level: .beginner, goals: [.travel]
    )
}
