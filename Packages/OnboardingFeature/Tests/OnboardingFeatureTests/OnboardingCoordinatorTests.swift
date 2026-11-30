import XCTest
import Domain
@testable import OnboardingFeature

@MainActor
final class OnboardingCoordinatorTests: XCTestCase {
    private let store = LearnerPlanStoreSpy()
    private var finishedPlans: [LearnerPlan] = []

    func test_start_opensTheNameStep() {
        let coordinator = makeCoordinator()

        coordinator.start()

        XCTAssertEqual(coordinator.path, [.name])
    }

    func test_advance_opensTheNextStep() async {
        let coordinator = makeCoordinator()
        coordinator.start()

        await coordinator.advance(from: .name)
        await coordinator.advance(from: .learningLanguage)

        XCTAssertEqual(coordinator.path, [.name, .learningLanguage, .ownLanguage])
    }

    func test_skipName_dropsTheNameAndOpensTheNextStep() async {
        let coordinator = makeCoordinator()
        coordinator.viewModel.name = "Sarah"
        coordinator.start()

        await coordinator.skipName()

        XCTAssertEqual(coordinator.viewModel.name, "")
        XCTAssertEqual(coordinator.path, [.name, .learningLanguage])
    }

    func test_goBack_closesTheStepOnTop() {
        let coordinator = makeCoordinator()
        coordinator.start()

        coordinator.goBack()

        XCTAssertTrue(coordinator.path.isEmpty)
    }

    func test_advance_fromTheLastStep_savesThePlanAndFinishes() async {
        let coordinator = makeAnsweredCoordinator()

        await coordinator.advance(from: .goals)

        XCTAssertEqual(store.savedPlans, [.sample])
        XCTAssertEqual(finishedPlans, [.sample])
    }

    func test_advance_fromTheLastStep_doesNotFinish_whenSavingFails() async {
        store.failure = SampleError()
        let coordinator = makeAnsweredCoordinator()

        await coordinator.advance(from: .goals)

        XCTAssertTrue(finishedPlans.isEmpty)
    }

    private func makeCoordinator() -> OnboardingCoordinator {
        OnboardingCoordinator(viewModel: OnboardingViewModel(planStore: store)) { [unowned self] plan in
            finishedPlans.append(plan)
        }
    }

    private func makeAnsweredCoordinator() -> OnboardingCoordinator {
        let coordinator = makeCoordinator()
        coordinator.viewModel.name = "Sarah"
        coordinator.viewModel.pickLearningLanguage(.spanish)
        coordinator.viewModel.ownLanguage = .english
        coordinator.viewModel.level = .beginner
        coordinator.viewModel.toggle(.travel)
        return coordinator
    }
}
