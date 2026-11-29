import Foundation

/// A short note about how a chat went, written by a model in the user's own language.
public struct ProgressSummary: Equatable, Sendable {
    public static let maxLength = 600

    public let text: String
    public let addedAt: Date
    public let source: AnswerSource

    public init(text: String, addedAt: Date, source: AnswerSource) {
        self.text = text
        self.addedAt = addedAt
        self.source = source
    }
}

/// What a model needs to write a summary: the chat, and the mistakes Jody fixed in it.
public struct ChatRecap: Equatable, Sendable {
    public let messages: [ChatMessage]
    public let fixes: [MistakeFix]

    public init(messages: [ChatMessage], fixes: [MistakeFix]) {
        self.messages = messages
        self.fixes = fixes
    }

    public var userMessageCount: Int {
        messages.count { $0.author == .user }
    }
}

public protocol ProgressSummarizing: Sendable {
    /// The summary's text and the model that wrote it.
    func summary(of recap: ChatRecap, for plan: LearnerPlan) async throws -> (text: String, source: AnswerSource)
}

/// Keeps the progress summaries on the server, which is the source of truth.
public protocol ProgressStoring: Sendable {
    func save(_ summary: ProgressSummary) async throws
    func latestSummary() async throws -> ProgressSummary?
    func deleteAllSummaries() async throws
}

public struct SummarizeProgressUseCase: Sendable {
    /// A chat shorter than this says too little about the user's progress.
    public static let minUserMessages = 3

    private let summarizer: any ProgressSummarizing
    private let store: any ProgressStoring
    private let now: @Sendable () -> Date

    public init(summarizer: any ProgressSummarizing, store: any ProgressStoring, now: @escaping @Sendable () -> Date = Date.init) {
        self.summarizer = summarizer
        self.store = store
        self.now = now
    }

    /// Writes the summary of a chat and saves it. Nil when the chat is too short to sum up.
    public func summarize(_ recap: ChatRecap, for plan: LearnerPlan) async throws -> ProgressSummary? {
        guard recap.userMessageCount >= Self.minUserMessages else { return nil }
        let written = try await summarizer.summary(of: recap, for: plan)
        let summary = ProgressSummary(
            text: String(written.text.trimmingCharacters(in: .whitespacesAndNewlines).prefix(ProgressSummary.maxLength)),
            addedAt: now(),
            source: written.source
        )
        try await store.save(summary)
        return summary
    }

    public func latestSummary() async throws -> ProgressSummary? {
        try await store.latestSummary()
    }
}
