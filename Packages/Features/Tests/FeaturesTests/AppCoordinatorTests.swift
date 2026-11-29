import XCTest
import Domain
@testable import Features

@MainActor
final class AppCoordinatorTests: XCTestCase {
    private let store = LearnerPlanStoreSpy()

    func test_start_showsOnboarding_whenNoPlanIsSaved() async {
        let coordinator = AppCoordinator(planStore: store)

        await coordinator.start()

        XCTAssertEqual(coordinator.stage, .onboarding)
    }

    func test_start_showsHome_whenAPlanIsSaved() async {
        store.storedPlan = .sample
        let coordinator = AppCoordinator(planStore: store)

        await coordinator.start()

        XCTAssertEqual(coordinator.stage, .home(.sample))
    }

    func test_start_showsCouldNotLoad_whenTheServerDoesNotAnswer() async {
        store.failure = SampleError()
        let coordinator = AppCoordinator(planStore: store)

        await coordinator.start()

        XCTAssertEqual(coordinator.stage, .couldNotLoad)
    }

    func test_finishOnboarding_showsHomeWithThePlan() async {
        let coordinator = AppCoordinator(planStore: store)
        await coordinator.start()

        coordinator.finishOnboarding(with: .sample)

        XCTAssertEqual(coordinator.stage, .home(.sample))
    }
}

extension AppCoordinatorTests {
    func test_dataDeleted_startsAgainAtOnboarding() async {
        let store = LearnerPlanStoreSpy()
        store.storedPlan = .sample
        let coordinator = AppCoordinator(planStore: store)
        await coordinator.start()

        coordinator.dataDeleted()

        XCTAssertEqual(coordinator.stage, .onboarding)
    }
}
