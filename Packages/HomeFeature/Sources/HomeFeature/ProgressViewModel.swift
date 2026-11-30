import Domain
import Observation

/// The "Your progress" section on Home: the latest summary, and the one written after a chat.
@MainActor
@Observable
public final class ProgressViewModel {
    public private(set) var summary: ProgressSummary?
    public private(set) var isWriting = false
    public private(set) var didFailToSave = false

    private let useCase: SummarizeProgressUseCase
    private let plan: LearnerPlan
    /// How many user messages the last written summary covered, so the same chat is never summed up twice.
    private var summarizedMessageCount = 0

    public init(useCase: SummarizeProgressUseCase, plan: LearnerPlan) {
        self.useCase = useCase
        self.plan = plan
    }

    /// Reads the latest summary from the server. With no answer, the section stays as it is.
    public func load() async {
        if let latest = try? await useCase.latestSummary() {
            summary = latest
        }
    }

    /// The user closed the chat. A chat with new messages, and at least 3 from the user, gets a new summary.
    public func chatClosed(with recap: ChatRecap) async {
        guard recap.userMessageCount > summarizedMessageCount, !isWriting else { return }
        isWriting = true
        didFailToSave = false
        defer { isWriting = false }
        do {
            guard let written = try await useCase.summarize(recap, for: plan) else { return }
            summary = written
            summarizedMessageCount = recap.userMessageCount
        } catch {
            didFailToSave = true
        }
    }
}
