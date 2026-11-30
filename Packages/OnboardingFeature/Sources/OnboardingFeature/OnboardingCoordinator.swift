import Domain
import Observation

/// Decides which onboarding step is on screen. The view model only holds the answers.
@MainActor
@Observable
public final class OnboardingCoordinator {
    public var path: [OnboardingStep] = []
    public let viewModel: OnboardingViewModel
    private let onFinished: (LearnerPlan) -> Void

    public init(viewModel: OnboardingViewModel, onFinished: @escaping (LearnerPlan) -> Void) {
        self.viewModel = viewModel
        self.onFinished = onFinished
    }

    /// Leaves the Welcome screen.
    public func start() {
        path = [.name]
    }

    public func advance(from step: OnboardingStep) async {
        if let nextStep = OnboardingStep(rawValue: step.rawValue + 1) {
            path.append(nextStep)
        } else if let plan = await viewModel.save() {
            onFinished(plan)
        }
    }

    public func skipName() async {
        viewModel.skipName()
        await advance(from: .name)
    }

    public func goBack() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }
}
