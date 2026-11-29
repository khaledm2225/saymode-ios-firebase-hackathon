import Domain

/// Stands in for the AI. It records each request and returns the fix it was given.
@MainActor
final class SentenceFixerSpy: SentenceFixing {
    var result: Result<SentenceFix, Error> = .success(.sample)
    private(set) var requests: [FixRequest] = []

    func fix(_ request: FixRequest) async throws -> SentenceFix {
        requests.append(request)
        return try result.get()
    }
}

/// Remembers whether the cloud was allowed. Tests only touch it from the main actor.
final class CloudConsentSpy: CloudConsent, @unchecked Sendable {
    private(set) var isCloudAllowed = false

    func allowCloud() {
        isCloudAllowed = true
    }
}

struct SampleError: Error, Equatable {}

extension SentenceFix {
    static let sample = SentenceFix(
        correctedSentence: "voy al gimnasio",
        mistake: "voy a el gimnasio",
        reason: "In Spanish, a + el (the) joins into al.",
        source: .onDevice
    )
}

/// Stands in for the server. It keeps the plan it was asked to save.
@MainActor
final class LearnerPlanStoreSpy: LearnerPlanStoring {
    var storedPlan: LearnerPlan?
    var failure: Error?
    private(set) var savedPlans: [LearnerPlan] = []

    func save(_ plan: LearnerPlan) async throws {
        if let failure { throw failure }
        savedPlans.append(plan)
        storedPlan = plan
    }

    func savedPlan() async throws -> LearnerPlan? {
        if let failure { throw failure }
        return storedPlan
    }
}

extension LearnerPlan {
    static let sample = try! LearnerPlan(
        name: "Sarah", learningLanguage: .spanish, ownLanguage: .english, level: .beginner, goals: [.travel]
    )
}

/// Stands in for the AI. It records each request and returns the explanation it was given.
@MainActor
final class WordExplainerSpy: WordExplaining {
    var result: Result<WordExplanation, Error> = .success(.sample)
    private(set) var requests: [WordRequest] = []

    func explain(_ request: WordRequest) async throws -> WordExplanation {
        requests.append(request)
        return try result.get()
    }
}

extension WordExplanation {
    static let sample = WordExplanation(
        word: "madrugar",
        pronunciation: "mah-droo-GAR",
        meaning: "to get up very early",
        example: "Mañana tengo que madrugar.",
        source: .onDevice
    )
}

/// Stands in for Jody. It records the chats it was sent and returns the reply it was given.
@MainActor
final class ChatReplierSpy: ChatReplying {
    var opening: Result<ChatMessage, Error> = .success(.jodyOpening)
    var reply: Result<JodyReply, Error> = .success(.sample)
    private(set) var histories: [[ChatMessage]] = []
    private(set) var openingCount = 0

    func openingMessage(for plan: LearnerPlan, dayPart: DayPart) async throws -> ChatMessage {
        openingCount += 1
        return try opening.get()
    }

    func reply(to history: [ChatMessage], for plan: LearnerPlan) async throws -> JodyReply {
        histories.append(history)
        return try reply.get()
    }
}

extension ChatMessage {
    static let jodyOpening = ChatMessage(author: .jody(.onDevice), text: "¿Qué tal tu mañana?")
}

extension JodyReply {
    static let sample = JodyReply(
        message: ChatMessage(author: .jody(.onDevice), text: "¡Qué bien! ¿Vas al gimnasio todos los días?"),
        fix: MistakeFix(wrote: "voy a el gimnasio", better: "voy al gimnasio", reason: "In Spanish, a + el (the) joins into al.")
    )
}
