#if DEBUG
import Domain
import Foundation

/// Keeps the learner plan in memory instead of on the server, so UI tests never touch the network.
/// `SAYMODE_LOCAL_DATA=empty` starts at onboarding. `SAYMODE_LOCAL_DATA=home` starts on Home with a saved plan.
actor LocalLearnerPlanStore: LearnerPlanStoring {
    static let environmentKey = "SAYMODE_LOCAL_DATA"

    /// Nil when the launch did not ask for local data.
    static func requested(in environment: [String: String] = ProcessInfo.processInfo.environment) -> LocalLearnerPlanStore? {
        switch environment[environmentKey] {
        case "empty": LocalLearnerPlanStore(plan: nil)
        case "home": LocalLearnerPlanStore(plan: try? LearnerPlan(
            name: "Sarah", learningLanguage: .spanish, ownLanguage: .english, level: .beginner, goals: [.travel]
        ))
        default: nil
        }
    }

    private var plan: LearnerPlan?

    private init(plan: LearnerPlan?) {
        self.plan = plan
    }

    func save(_ plan: LearnerPlan) {
        self.plan = plan
    }

    func savedPlan() -> LearnerPlan? {
        plan
    }

    func deletePlan() {
        plan = nil
    }
}

/// The debug stand in for the user's hidden account. There is nothing to delete.
struct LocalUserAccount: UserAccount {
    func delete() {}
}
#endif
