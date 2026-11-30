import Foundation

/// One message in the chat with Jody.
public struct ChatMessage: Equatable, Sendable, Identifiable {
    public enum Author: Equatable, Sendable {
        case user
        /// Jody's messages carry the model that wrote them, for the "who answered" badge.
        case jody(AnswerSource)
    }

    public let id: UUID
    public let author: Author
    public let text: String
    /// Jody's message in the user's own language. Only an intermediate learner gets it.
    public let translation: String?
    /// A short phrase in the language being learned that the user can answer with. Only a beginner gets it.
    public let phraseToTry: String?

    public init(id: UUID = UUID(), author: Author, text: String, translation: String? = nil, phraseToTry: String? = nil) {
        self.id = id
        self.author = author
        self.text = text
        self.translation = translation
        self.phraseToTry = phraseToTry
    }
}

/// A mistake Jody fixed in the user's last message.
public struct MistakeFix: Equatable, Sendable {
    public let wrote: String
    public let better: String
    /// Written in the user's own language.
    public let reason: String
    /// The model that wrote the fix, for the "who answered" badge.
    public let source: AnswerSource

    public init(wrote: String, better: String, reason: String, source: AnswerSource) {
        self.wrote = wrote
        self.better = better
        self.reason = reason
        self.source = source
    }
}

/// What Jody sends back: her message, and the fix when the user's message had a mistake.
public struct JodyReply: Equatable, Sendable {
    public let message: ChatMessage
    public let fix: MistakeFix?

    public init(message: ChatMessage, fix: MistakeFix?) {
        self.message = message
        self.fix = fix
    }
}

public protocol ChatReplying: Sendable {
    /// Jody starts the chat herself, with a question about the user's day.
    func openingMessage(for plan: LearnerPlan, dayPart: DayPart) async throws -> ChatMessage
    /// - Parameter history: The chat so far. Its last message is the user's.
    func reply(to history: [ChatMessage], for plan: LearnerPlan) async throws -> JodyReply
}

public enum ChatError: Error, Equatable {
    case emptyMessage
    case messageTooLong
}

public struct ChatWithJodyUseCase: Sendable {
    /// What the user types is untrusted input, so it is capped before it reaches a model.
    public static let maxMessageLength = 500
    /// Only the latest messages go to the model, so a long chat still fits the on-device model.
    public static let historyLimit = 8

    private let replier: any ChatReplying

    public init(replier: any ChatReplying) {
        self.replier = replier
    }

    public func start(for plan: LearnerPlan, dayPart: DayPart) async throws -> ChatMessage {
        try await replier.openingMessage(for: plan, dayPart: dayPart)
    }

    /// Checks the user's text and turns it into a message.
    public func message(from text: String) throws -> ChatMessage {
        let text = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { throw ChatError.emptyMessage }
        guard text.count <= Self.maxMessageLength else { throw ChatError.messageTooLong }
        return ChatMessage(author: .user, text: text)
    }

    public func reply(to history: [ChatMessage], for plan: LearnerPlan) async throws -> JodyReply {
        try await replier.reply(to: Array(history.suffix(Self.historyLimit)), for: plan)
    }
}
