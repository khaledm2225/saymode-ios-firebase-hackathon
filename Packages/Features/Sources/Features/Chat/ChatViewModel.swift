import Domain
import Foundation
import Observation

/// One row of the chat page: a message, or the card for a mistake Jody fixed.
public enum ChatEntry: Equatable, Identifiable, Sendable {
    case message(ChatMessage)
    case fix(id: UUID, MistakeFix)

    public var id: UUID {
        switch self {
        case .message(let message): message.id
        case .fix(let id, _): id
        }
    }

    var message: ChatMessage? {
        if case .message(let message) = self { message } else { nil }
    }

    var fix: MistakeFix? {
        if case .fix(_, let fix) = self { fix } else { nil }
    }
}

/// The chat with Jody. It lives as long as Home does, so closing the chat page keeps the messages.
/// The messages stay in memory only and are never saved.
@MainActor
@Observable
public final class ChatViewModel {
    public private(set) var entries: [ChatEntry] = []
    public var draft = ""
    /// When Jody wrote her opening message. Nil until the chat starts.
    public private(set) var startedAt: Date?
    public private(set) var isJodyTyping = false
    public private(set) var didFailToAnswer = false
    public private(set) var isDraftTooLong = false
    /// True while the page asks whether the text may go to the cloud model.
    public var isAskingForCloudPermission = false
    private var isCloudQuestionUnanswered = false

    public let plan: LearnerPlan
    private let useCase: ChatWithJodyUseCase
    private let consent: any CloudConsent
    private let now: () -> Date

    public init(useCase: ChatWithJodyUseCase, consent: any CloudConsent, plan: LearnerPlan, now: @escaping () -> Date = Date.init) {
        self.useCase = useCase
        self.consent = consent
        self.plan = plan
        self.now = now
    }

    public var messages: [ChatMessage] {
        entries.compactMap(\.message)
    }

    public var userMessageCount: Int {
        messages.count { $0.author == .user }
    }

    /// The chat and its fixed mistakes, for the progress summary.
    public var recap: ChatRecap {
        ChatRecap(messages: messages, fixes: entries.compactMap(\.fix))
    }

    public var latestJodyMessage: ChatMessage? {
        messages.last { $0.author != .user }
    }

    public var canSend: Bool {
        !isJodyTyping && !draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    /// Jody starts the chat the first time the page opens.
    public func open() async {
        guard entries.isEmpty, !isJodyTyping else { return }
        await askJody()
    }

    public func send() async {
        guard canSend else { return }
        do {
            let message = try useCase.message(from: draft)
            entries.append(.message(message))
            draft = ""
            isDraftTooLong = false
            await askJody()
        } catch {
            isDraftTooLong = true
        }
    }

    /// Asks again for the answer that failed. The user's message is already in the chat.
    public func tryAgain() async {
        await askJody()
    }

    /// The user said yes to the cloud. The choice is saved, and Jody answers the waiting message.
    public func allowCloud() async {
        consent.allowCloud()
        isCloudQuestionUnanswered = false
        isAskingForCloudPermission = false
        await askJody()
    }

    public func declineCloud() {
        isCloudQuestionUnanswered = false
        isAskingForCloudPermission = false
        didFailToAnswer = true
    }

    /// The sheet went away. A swipe closes it without a tap on either button,
    /// and that counts as a no, so the chat shows the retry line and is never left empty.
    public func cloudQuestionClosed() {
        guard isCloudQuestionUnanswered else { return }
        declineCloud()
    }

    /// Gets Jody's next message: her opening when the chat is empty, her reply otherwise.
    private func askJody() async {
        isJodyTyping = true
        didFailToAnswer = false
        defer { isJodyTyping = false }
        do {
            if messages.isEmpty {
                let startTime = now()
                entries.append(.message(try await useCase.start(for: plan, dayPart: DayPart(date: startTime))))
                startedAt = startTime
            } else {
                let reply = try await useCase.reply(to: messages, for: plan)
                if let fix = reply.fix {
                    entries.append(.fix(id: UUID(), fix))
                }
                entries.append(.message(reply.message))
            }
        } catch AnswerError.cloudPermissionNeeded {
            isCloudQuestionUnanswered = true
            isAskingForCloudPermission = true
        } catch {
            didFailToAnswer = true
        }
    }
}
