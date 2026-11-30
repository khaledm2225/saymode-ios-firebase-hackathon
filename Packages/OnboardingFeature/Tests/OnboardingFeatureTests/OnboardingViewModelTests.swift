import XCTest
import Domain
@testable import OnboardingFeature

@MainActor
final class OnboardingViewModelTests: XCTestCase {
    private let store = LearnerPlanStoreSpy()

    func test_canContinue_fromName_needsAName() {
        let viewModel = makeViewModel()
        XCTAssertFalse(viewModel.canContinue(from: .name))

        viewModel.name = "Sarah"
        XCTAssertTrue(viewModel.canContinue(from: .name))

        viewModel.name = String(repeating: "a", count: LearnerPlan.maxNameLength + 1)
        XCTAssertFalse(viewModel.canContinue(from: .name))
    }

    func test_canContinue_fromEachChoice_needsAnAnswer() {
        let viewModel = makeViewModel()
        XCTAssertFalse(viewModel.canContinue(from: .learningLanguage))
        XCTAssertFalse(viewModel.canContinue(from: .ownLanguage))
        XCTAssertFalse(viewModel.canContinue(from: .level))
        XCTAssertFalse(viewModel.canContinue(from: .goals))

        viewModel.pickLearningLanguage(.spanish)
        viewModel.ownLanguage = .english
        viewModel.level = .beginner
        viewModel.toggle(.travel)

        XCTAssertTrue(viewModel.canContinue(from: .learningLanguage))
        XCTAssertTrue(viewModel.canContinue(from: .ownLanguage))
        XCTAssertTrue(viewModel.canContinue(from: .level))
        XCTAssertTrue(viewModel.canContinue(from: .goals))
    }

    func test_pickLearningLanguage_clearsTheOwnLanguage_whenItIsTheSame() {
        let viewModel = makeViewModel()
        viewModel.ownLanguage = .spanish

        viewModel.pickLearningLanguage(.spanish)

        XCTAssertNil(viewModel.ownLanguage)
    }

    func test_toggle_addsAGoal_thenRemovesIt() {
        let viewModel = makeViewModel()

        viewModel.toggle(.work)
        XCTAssertEqual(viewModel.goals, [.work])

        viewModel.toggle(.work)
        XCTAssertTrue(viewModel.goals.isEmpty)
    }

    func test_skipName_dropsWhatWasTyped() {
        let viewModel = makeViewModel()
        viewModel.name = "Sarah"

        viewModel.skipName()

        XCTAssertEqual(viewModel.name, "")
    }

    func test_save_storesThePlanAndReturnsIt() async {
        let viewModel = makeAnsweredViewModel()

        let plan = await viewModel.save()

        XCTAssertEqual(plan, .sample)
        XCTAssertEqual(store.savedPlans, [.sample])
        XCTAssertFalse(viewModel.didFailToSave)
    }

    func test_save_showsTheFailure_whenTheServerDoesNotAnswer() async {
        store.failure = SampleError()
        let viewModel = makeAnsweredViewModel()

        let plan = await viewModel.save()

        XCTAssertNil(plan)
        XCTAssertTrue(viewModel.didFailToSave)
        XCTAssertFalse(viewModel.isSaving)
    }

    private func makeViewModel() -> OnboardingViewModel {
        OnboardingViewModel(planStore: store)
    }

    private func makeAnsweredViewModel() -> OnboardingViewModel {
        let viewModel = makeViewModel()
        viewModel.name = "Sarah"
        viewModel.pickLearningLanguage(.spanish)
        viewModel.ownLanguage = .english
        viewModel.level = .beginner
        viewModel.toggle(.travel)
        return viewModel
    }
}
