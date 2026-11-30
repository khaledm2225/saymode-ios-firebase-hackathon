import XCTest
import Domain
@testable import SettingsFeature

@MainActor
final class SettingsViewModelTests: XCTestCase {
    private let planStore = LearnerPlanStoreSpy()
    private let progressStore = ProgressStoreSpy()
    private let account = UserAccountSpy()
    private let consent = CloudConsentSpy()
    private var deletedCount = 0

    func test_askToDelete_showsTheQuestion_andDeletesNothing() {
        let viewModel = makeViewModel()

        viewModel.askToDelete()

        XCTAssertTrue(viewModel.isConfirmingDelete)
        XCTAssertFalse(account.isDeleted)
    }

    func test_deleteMyData_deletesEverything_andTellsTheApp() async {
        planStore.storedPlan = .sample
        let viewModel = makeViewModel()

        await viewModel.deleteMyData()

        XCTAssertNil(planStore.storedPlan)
        XCTAssertTrue(progressStore.didDeleteAll)
        XCTAssertTrue(account.isDeleted)
        XCTAssertEqual(deletedCount, 1)
        XCTAssertFalse(viewModel.didFailToDelete)
    }

    func test_deleteMyData_showsTheFailure_andStaysInTheApp_whenTheServerDoesNotAnswer() async {
        progressStore.failure = SampleError()
        let viewModel = makeViewModel()

        await viewModel.deleteMyData()

        XCTAssertTrue(viewModel.didFailToDelete)
        XCTAssertFalse(viewModel.isDeleting)
        XCTAssertFalse(account.isDeleted)
        XCTAssertEqual(deletedCount, 0)
    }

    private func makeViewModel() -> SettingsViewModel {
        SettingsViewModel(
            useCase: DeleteMyDataUseCase(planStore: planStore, progressStore: progressStore, account: account, consent: consent)
        ) { [unowned self] in
            deletedCount += 1
        }
    }
}
