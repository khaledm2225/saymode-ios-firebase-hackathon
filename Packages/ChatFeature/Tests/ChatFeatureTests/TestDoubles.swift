import Domain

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

/// Remembers whether the cloud was allowed. Tests only touch it from the main actor.
final class CloudConsentSpy: CloudConsent, @unchecked Sendable {
    private(set) var isCloudAllowed = false

    func allowCloud() {
        isCloudAllowed = true
    }

    func forgetChoice() {
        isCloudAllowed = false
    }
}

/// Stands in for the iPhone's voice and plays no sound. It records what it was asked to read,
/// and a reading goes on until it is stopped or the test ends it.
@MainActor
final class MessageSpeakerSpy: MessageSpeaking {
    var languagesWithoutVoice: Set<Language> = []
    private(set) var readings: [[SpokenPassage]] = []
    private var endOfReading: CheckedContinuation<Void, Never>?
    private let (startedReadings, readingStarted) = AsyncStream.makeStream(of: Void.self)

    var isReading: Bool {
        endOfReading != nil
    }

    func canSpeak(_ language: Language) -> Bool {
        !languagesWithoutVoice.contains(language)
    }

    func speak(_ passages: [SpokenPassage]) async {
        readings.append(passages)
        readingStarted.yield()
        await withCheckedContinuation { endOfReading = $0 }
    }

    func stop() {
        endReading()
    }

    /// The voice reached the end of the passages by itself.
    func finishReading() {
        endReading()
    }

    private func endReading() {
        endOfReading?.resume()
        endOfReading = nil
    }

    /// Returns once the voice was asked to read. Each call waits for one more reading.
    func waitUntilAskedToRead() async {
        for await _ in startedReadings { return }
    }
}

struct SampleError: Error, Equatable {}

extension ChatMessage {
    static let jodyOpening = ChatMessage(author: .jody(.onDevice), text: "¿Qué tal tu mañana?")
    /// What Jody writes to the beginner in `LearnerPlan.sample`: English, with a Spanish phrase to try.
    static let jodyToBeginner = ChatMessage(author: .jody(.onDevice), text: "How is your morning going?", phraseToTry: "Muy bien, gracias")
}

extension JodyReply {
    static let sample = JodyReply(
        message: ChatMessage(author: .jody(.onDevice), text: "¡Qué bien! ¿Vas al gimnasio todos los días?"),
        fix: MistakeFix(wrote: "voy a el gimnasio", better: "voy al gimnasio", reason: "In Spanish, a + el (the) joins into al.", source: .onDevice)
    )
}

extension LearnerPlan {
    static let sample = try! LearnerPlan(
        name: "Sarah", learningLanguage: .spanish, ownLanguage: .english, level: .beginner, goals: [.travel]
    )
}
