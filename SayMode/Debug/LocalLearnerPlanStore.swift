#if DEBUG
import Domain
import Foundation

/// Keeps the learner plan in memory instead of on the server.
/// UI tests ask for it with `SAYMODE_LOCAL_DATA=1`, so they never touch the network.
actor LocalLearnerPlanStore: LearnerPlanStoring {
    static let environmentKey = "SAYMODE_LOCAL_DATA"

    static var isRequested: Bool {
        ProcessInfo.processInfo.environment[environmentKey] == "1"
    }

    private var plan: LearnerPlan?

    func save(_ plan: LearnerPlan) {
        self.plan = plan
    }

    func savedPlan() -> LearnerPlan? {
        plan
    }
}
#endif
