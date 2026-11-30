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

/// Stands in for the server's `Progress` collection.
@MainActor
final class ProgressStoreSpy: ProgressStoring {
    var latest: ProgressSummary?
    var failure: Error?
    private(set) var saved: [ProgressSummary] = []
    private(set) var didDeleteAll = false

    func save(_ summary: ProgressSummary) async throws {
        if let failure { throw failure }
        saved.append(summary)
        latest = summary
    }

    func latestSummary() async throws -> ProgressSummary? {
        if let failure { throw failure }
        return latest
    }

    func deleteAllSummaries() async throws {
        if let failure { throw failure }
        didDeleteAll = true
        latest = nil
    }
}

/// Stands in for the user's hidden account.
@MainActor
final class UserAccountSpy: UserAccount {
    var failure: Error?
    private(set) var isDeleted = false

    func delete() async throws {
        if let failure { throw failure }
        isDeleted = true
    }
}

/// Remembers whether the cloud was allowed. Tests only touch it from the main actor.
final class CloudConsentSpy: CloudConsent, @unchecked Sendable {
    private(set) var isCloudAllowed = false

    func allowCloud() {
        isCloudAllowed = true
    }

    func forgetChoice() {
        isCloudAllowed = false
    }
}

struct SampleError: Error, Equatable {}

extension LearnerPlan {
    static let sample = try! LearnerPlan(
        name: "Sarah", learningLanguage: .spanish, ownLanguage: .english, level: .beginner, goals: [.travel]
    )
}
