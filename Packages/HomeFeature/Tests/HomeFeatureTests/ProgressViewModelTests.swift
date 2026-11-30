import XCTest
import Domain
@testable import HomeFeature

@MainActor
final class ProgressViewModelTests: XCTestCase {
    private let summarizer = ProgressSummarizerSpy()
    private let store = ProgressStoreSpy()
    private let date = Date(timeIntervalSince1970: 1_796_000_000)

    func test_load_showsTheLatestSavedSummary() async {
        let saved = ProgressSummary(text: "You talked about work.", addedAt: date, source: .cloud)
        store.latest = saved
        let viewModel = makeViewModel()

        await viewModel.load()

        XCTAssertEqual(viewModel.summary, saved)
    }

    func test_load_showsNothing_whenTheServerDoesNotAnswer() async {
        store.failure = SampleError()
        let viewModel = makeViewModel()

        await viewModel.load()

        XCTAssertNil(viewModel.summary)
    }

    func test_chatClosed_writesAndShowsTheSummary_after3UserMessages() async {
        let viewModel = makeViewModel()

        await viewModel.chatClosed(with: .sample(userMessages: 3))

        XCTAssertEqual(viewModel.summary, ProgressSummary(text: "You talked about the gym. Jody fixed 1 mistake.", addedAt: date, source: .onDevice))
        XCTAssertEqual(store.saved.count, 1)
        XCTAssertFalse(viewModel.isWriting)
    }

    func test_chatClosed_doesNothing_under3UserMessages() async {
        let viewModel = makeViewModel()

        await viewModel.chatClosed(with: .sample(userMessages: 2))

        XCTAssertNil(viewModel.summary)
        XCTAssertTrue(store.saved.isEmpty)
    }

    func test_chatClosed_doesNotWriteAgain_whenTheChatHasNoNewMessages() async {
        let viewModel = makeViewModel()
        await viewModel.chatClosed(with: .sample(userMessages: 3))

        await viewModel.chatClosed(with: .sample(userMessages: 3))

        XCTAssertEqual(summarizer.recaps.count, 1)
    }

    func test_chatClosed_keepsTheOldSummary_andShowsTheFailure_whenSavingFails() async {
        let old = ProgressSummary(text: "You talked about work.", addedAt: date, source: .cloud)
        store.latest = old
        let viewModel = makeViewModel()
        await viewModel.load()
        store.failure = SampleError()

        await viewModel.chatClosed(with: .sample(userMessages: 3))

        XCTAssertEqual(viewModel.summary, old)
        XCTAssertTrue(viewModel.didFailToSave)
    }

    private func makeViewModel() -> ProgressViewModel {
        let date = date
        return ProgressViewModel(
            useCase: SummarizeProgressUseCase(summarizer: summarizer, store: store, now: { date }),
            plan: .sample
        )
    }
}
