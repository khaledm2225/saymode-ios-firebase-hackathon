import Domain
import Observation

/// Decides what the whole app shows: onboarding for a new user, Home for a user with a saved plan.
@MainActor
@Observable
public final class AppCoordinator {
    public enum Stage: Equatable {
        case loading
        case couldNotLoad
        case onboarding
        case home(LearnerPlan)
    }

    public private(set) var stage: Stage = .loading
    private let planStore: any LearnerPlanStoring

    public init(planStore: any LearnerPlanStoring) {
        self.planStore = planStore
    }

    /// Asks the server for the saved plan. The server is the source of truth, not the phone.
    public func start() async {
        stage = .loading
        do {
            stage = try await planStore.savedPlan().map(Stage.home) ?? .onboarding
        } catch {
            stage = .couldNotLoad
        }
    }

    public func finishOnboarding(with plan: LearnerPlan) {
        stage = .home(plan)
    }

    /// The user deleted their data, so the app starts again like a new install.
    public func dataDeleted() {
        stage = .onboarding
    }
}
