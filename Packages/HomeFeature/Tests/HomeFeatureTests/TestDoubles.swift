import Domain

/// Stands in for the model that writes the progress summary.
@MainActor
final class ProgressSummarizerSpy: ProgressSummarizing {
    var failure: Error?
    private(set) var recaps: [ChatRecap] = []

    func summary(of recap: ChatRecap, for plan: LearnerPlan) async throws -> (text: String, source: AnswerSource) {
        if let failure { throw failure }
        recaps.append(recap)
        return ("You talked about the gym. Jody fixed 1 mistake.", .onDevice)
    }
}

/// Stands in for the server's `Progress` collection.
@MainActor
final class ProgressStoreSpy: ProgressStoring {
    var latest: ProgressSummary?
    var failure: Error?
    private(set) var saved: [ProgressSummary] = []
    private(set) var didDeleteAll = false

    func save(_ summary: ProgressSummary) async throws {
        if let failure { throw failure }
        saved.append(summary)
        latest = summary
    }

    func latestSummary() async throws -> ProgressSummary? {
        if let failure { throw failure }
        return latest
    }

    func deleteAllSummaries() async throws {
        if let failure { throw failure }
        didDeleteAll = true
        latest = nil
    }
}

struct SampleError: Error, Equatable {}

extension ChatRecap {
    /// A chat with the given number of user messages and one fixed mistake.
    static func sample(userMessages count: Int) -> ChatRecap {
        ChatRecap(
            messages: (0..<count).map { ChatMessage(author: .user, text: "Mensaje \($0)") },
            fixes: [MistakeFix(wrote: "a el", better: "al", reason: "a + el joins into al.", source: .onDevice)]
        )
    }
}

extension LearnerPlan {
    static let sample = try! LearnerPlan(
        name: "Sarah", learningLanguage: .spanish, ownLanguage: .english, level: .beginner, goals: [.travel]
    )
}
