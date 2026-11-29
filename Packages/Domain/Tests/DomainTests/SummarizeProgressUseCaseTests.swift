import XCTest
import Domain

@MainActor
final class SummarizeProgressUseCaseTests: XCTestCase {
    private let summarizer = ProgressSummarizerSpy()
    private let store = ProgressStoreSpy()
    private let plan = try! LearnerPlan(name: "Sarah", learningLanguage: .spanish, ownLanguage: .english, level: .beginner, goals: [.travel])
    private let date = Date(timeIntervalSince1970: 1_796_000_000)

    func test_summarize_writesTheSummary_savesIt_andReturnsIt() async throws {
        let summary = try await makeUseCase().summarize(recap(userMessages: 3), for: plan)

        let expected = ProgressSummary(text: "You talked about the gym.", addedAt: date, source: .onDevice)
        XCTAssertEqual(summary, expected)
        XCTAssertEqual(store.saved, [expected])
    }

    func test_summarize_doesNothing_whenTheChatHasUnder3UserMessages() async throws {
        let summary = try await makeUseCase().summarize(recap(userMessages: 2), for: plan)

        XCTAssertNil(summary)
        XCTAssertEqual(summarizer.recaps.count, 0)
        XCTAssertTrue(store.saved.isEmpty)
    }

    func test_summarize_cutsASummaryThatIsTooLong() async throws {
        summarizer.text = String(repeating: "a", count: ProgressSummary.maxLength + 50)

        let summary = try await makeUseCase().summarize(recap(userMessages: 3), for: plan)

        XCTAssertEqual(summary?.text.count, ProgressSummary.maxLength)
    }

    func test_latestSummary_comesFromTheStore() async throws {
        let stored = ProgressSummary(text: "You talked about work.", addedAt: date, source: .cloud)
        store.latest = stored

        let latest = try await makeUseCase().latestSummary()

        XCTAssertEqual(latest, stored)
    }

    private func makeUseCase() -> SummarizeProgressUseCase {
        let date = date
        return SummarizeProgressUseCase(summarizer: summarizer, store: store, now: { date })
    }

    private func recap(userMessages count: Int) -> ChatRecap {
        ChatRecap(messages: (0..<count).map { ChatMessage(author: .user, text: "Message \($0)") }, fixes: [])
    }
}

@MainActor
final class ProgressSummarizerSpy: ProgressSummarizing {
    var text = "  You talked about the gym. \n"
    private(set) var recaps: [ChatRecap] = []

    func summary(of recap: ChatRecap, for plan: LearnerPlan) async throws -> (text: String, source: AnswerSource) {
        recaps.append(recap)
        return (text, .onDevice)
    }
}

@MainActor
final class ProgressStoreSpy: ProgressStoring {
    var latest: ProgressSummary?
    private(set) var saved: [ProgressSummary] = []

    func save(_ summary: ProgressSummary) async throws {
        saved.append(summary)
    }

    func latestSummary() async throws -> ProgressSummary? {
        latest
    }

    func deleteAllSummaries() async throws {
        saved.removeAll()
    }
}
