import XCTest
import Domain
@testable import AIKit

@MainActor
final class HybridChatReplierTests: XCTestCase {
    private let history = [
        ChatMessage(author: .jody(.onDevice), text: "¿Qué tal tu mañana?"),
        ChatMessage(author: .user, text: "Hoy voy a el gimnasio.")
    ]

    // MARK: Opening message

    func test_openingMessage_isJodysMessageWithItsSource() async throws {
        let engine = EngineSpy(answering: AdvancedChatDraft(message: "¡Buenos días, Sarah! ¿Qué tal tu mañana?"))

        let message = try await makeReplier(onDeviceEngine: engine).openingMessage(for: plan(.advanced), dayPart: .morning)

        XCTAssertEqual(message.text, "¡Buenos días, Sarah! ¿Qué tal tu mañana?")
        XCTAssertEqual(message.author, .jody(.onDevice))
        XCTAssertEqual(engine.prompts, ["Start the chat. Greet the learner and ask one question about their morning. Do not say what time it is."])
        XCTAssertEqual(engine.instructions, [ChatPrompt.instructions(for: plan(.advanced))])
    }

    func test_openingMessage_comesWithAPhraseToTry_forABeginner() async throws {
        let engine = EngineSpy(answering: BeginnerChatDraft.sample)

        let message = try await makeReplier(onDeviceEngine: engine).openingMessage(for: plan(.beginner), dayPart: .morning)

        XCTAssertEqual(message.text, "That sounds great! Do you go to the gym every day?")
        XCTAssertEqual(message.phraseToTry, "Sí, todos los días")
        XCTAssertNil(message.translation)
    }

    func test_openingMessage_comesWithItsTranslation_forAnIntermediateLearner() async throws {
        let engine = EngineSpy(answering: IntermediateChatDraft.sample)

        let message = try await makeReplier(onDeviceEngine: engine).openingMessage(for: plan(.intermediate), dayPart: .morning)

        XCTAssertEqual(message.text, "¡Qué bien! ¿Vas al gimnasio todos los días?")
        XCTAssertEqual(message.translation, "That sounds great! Do you go to the gym every day?")
        XCTAssertNil(message.phraseToTry)
    }

    func test_openingMessage_hasNoTranslationAndNoPhrase_forAnAdvancedLearner() async throws {
        let engine = EngineSpy(answering: AdvancedChatDraft.sample)

        let message = try await makeReplier(onDeviceEngine: engine).openingMessage(for: plan(.advanced), dayPart: .morning)

        XCTAssertNil(message.translation)
        XCTAssertNil(message.phraseToTry)
    }

    func test_openingMessage_retriesInCloud_whenTheOnDeviceMessageRepeatsItself() async throws {
        let engine = EngineSpy(answering: AdvancedChatDraft(message: String(repeating: "¡Hola! ", count: 80)))

        let message = try await makeReplier(onDeviceEngine: engine).openingMessage(for: plan(.advanced), dayPart: .morning)

        XCTAssertEqual(message.author, .jody(.cloud))
        XCTAssertEqual(message.text, AdvancedChatDraft.sample.message)
    }

    // MARK: Reply

    func test_reply_returnsJodysMessageAndTheFix() async throws {
        let engine = EngineSpy(answering: AdvancedChatDraft.sample)
        engine.otherAnswers = [FixDraft.sample]

        let reply = try await makeReplier(onDeviceEngine: engine).reply(to: history, for: plan(.advanced))

        XCTAssertEqual(reply.message.text, "¡Qué bien! ¿Vas al gimnasio todos los días?")
        XCTAssertEqual(reply.message.author, .jody(.onDevice))
        XCTAssertEqual(reply.fix, MistakeFix(wrote: "voy a el gimnasio", better: "voy al gimnasio", reason: "In Spanish, a + el (the) joins into al.", source: .onDevice))
    }

    func test_reply_marksTheFixAsWrittenInCloud_whenTheOnDeviceModelHasNoFix() async throws {
        // The on-device model writes Jody's message but holds no fix, so the cloud model writes the fix.
        let onDeviceEngine = EngineSpy(answering: AdvancedChatDraft.sample)
        let cloudEngine = EngineSpy(answering: FixDraft.sample)
        let replier = HybridChatReplier(generator: .make(onDeviceEngine: onDeviceEngine, cloudEngine: cloudEngine))

        let reply = try await replier.reply(to: history, for: plan(.advanced))

        XCTAssertEqual(reply.message.author, .jody(.onDevice))
        XCTAssertEqual(reply.fix?.source, .cloud)
    }

    func test_reply_comesWithAPhraseToTry_forABeginner() async throws {
        let engine = EngineSpy(answering: BeginnerChatDraft.sample)

        let reply = try await makeReplier(onDeviceEngine: engine).reply(to: history, for: plan(.beginner))

        XCTAssertEqual(reply.message.text, "That sounds great! Do you go to the gym every day?")
        XCTAssertEqual(reply.message.phraseToTry, "Sí, todos los días")
        XCTAssertNil(reply.message.translation)
    }

    func test_reply_comesWithItsTranslation_forAnIntermediateLearner() async throws {
        let engine = EngineSpy(answering: IntermediateChatDraft.sample)

        let reply = try await makeReplier(onDeviceEngine: engine).reply(to: history, for: plan(.intermediate))

        XCTAssertEqual(reply.message.text, "¡Qué bien! ¿Vas al gimnasio todos los días?")
        XCTAssertEqual(reply.message.translation, "That sounds great! Do you go to the gym every day?")
        XCTAssertNil(reply.message.phraseToTry)
    }

    func test_reply_hasNoPhraseToTry_whenTheBeginnersPhraseIsBlank() async throws {
        let engine = EngineSpy(answering: BeginnerChatDraft(message: "How was your morning?", phraseToTry: " \n"))

        let reply = try await makeReplier(onDeviceEngine: engine).reply(to: history, for: plan(.beginner))

        XCTAssertEqual(reply.message.author, .jody(.onDevice))
        XCTAssertNil(reply.message.phraseToTry)
    }

    func test_reply_hasNoTranslation_whenTheTranslationIsBlank() async throws {
        let engine = EngineSpy(answering: IntermediateChatDraft(message: "¿Qué tal tu mañana?", translation: ""))

        let reply = try await makeReplier(onDeviceEngine: engine).reply(to: history, for: plan(.intermediate))

        XCTAssertEqual(reply.message.author, .jody(.onDevice))
        XCTAssertNil(reply.message.translation)
    }

    func test_reply_hasNoPhraseToTry_whenThePhraseRepeatsItself() async throws {
        let repeatedPhrase = String(repeating: "Sí, todos los días. ", count: 20)
        let engine = EngineSpy(answering: BeginnerChatDraft(message: "How was your morning?", phraseToTry: repeatedPhrase))

        let reply = try await makeReplier(onDeviceEngine: engine).reply(to: history, for: plan(.beginner))

        XCTAssertEqual(reply.message.author, .jody(.onDevice))
        XCTAssertEqual(reply.message.text, "How was your morning?")
        XCTAssertNil(reply.message.phraseToTry)
    }

    func test_reply_hasNoTranslation_whenTheTranslationRepeatsItself() async throws {
        let repeatedTranslation = String(repeating: "How was your morning? ", count: 20)
        let engine = EngineSpy(answering: IntermediateChatDraft(message: "¿Qué tal tu mañana?", translation: repeatedTranslation))

        let reply = try await makeReplier(onDeviceEngine: engine).reply(to: history, for: plan(.intermediate))

        XCTAssertEqual(reply.message.author, .jody(.onDevice))
        XCTAssertEqual(reply.message.text, "¿Qué tal tu mañana?")
        XCTAssertNil(reply.message.translation)
    }

    func test_reply_asksOnlyForTheDraftOfTheLearnersLevel() async throws {
        // The on-device model holds drafts of the other two levels, so it has no answer for a beginner.
        let engine = EngineSpy(answering: IntermediateChatDraft.sample)
        engine.otherAnswers = [AdvancedChatDraft.sample]

        let reply = try await makeReplier(onDeviceEngine: engine).reply(to: history, for: plan(.beginner))

        XCTAssertEqual(reply.message.author, .jody(.cloud))
        XCTAssertEqual(reply.message.text, BeginnerChatDraft.sample.message)
    }

    func test_reply_hasNoFix_whenTheMessageHadNoMistake() async throws {
        let engine = EngineSpy(answering: AdvancedChatDraft.sample)
        engine.otherAnswers = [FixDraft(correctedSentence: "Hoy voy al gimnasio.", mistake: "", reason: "")]

        let reply = try await makeReplier(onDeviceEngine: engine).reply(to: history, for: plan(.advanced))

        XCTAssertNil(reply.fix)
    }

    func test_reply_stillComes_whenTheFixFails() async throws {
        let engine = EngineSpy(answering: AdvancedChatDraft.sample)

        let reply = try await makeReplier(onDeviceEngine: engine).reply(to: history, for: plan(.advanced))

        XCTAssertNil(reply.fix)
        XCTAssertEqual(reply.message.text, AdvancedChatDraft.sample.message)
    }

    func test_reply_sendsTheChatInThePrompt_andTheRulesInTheInstructions() async throws {
        let engine = EngineSpy(answering: BeginnerChatDraft.sample)

        _ = try await makeReplier(onDeviceEngine: engine).reply(to: history, for: plan(.beginner))

        let chatPrompt = "The chat so far:\nJody: ¿Qué tal tu mañana?\nLearner: Hoy voy a el gimnasio.\nWrite Jody's next message."
        XCTAssertTrue(engine.prompts.contains(chatPrompt))
        XCTAssertTrue(engine.instructions.allSatisfy { !$0.contains("gimnasio") })
        XCTAssertTrue(engine.instructions.contains(ChatPrompt.instructions(for: plan(.beginner))))
    }

    func test_reply_retriesInCloud_whenTheOnDeviceMessageIsBlank() async throws {
        let blankDrafts: [(Level, any Sendable)] = [
            (.beginner, BeginnerChatDraft(message: " ", phraseToTry: "Sí, todos los días")),
            (.intermediate, IntermediateChatDraft(message: " ", translation: "How was your morning?")),
            (.advanced, AdvancedChatDraft(message: " "))
        ]

        for (level, draft) in blankDrafts {
            let reply = try await makeReplier(onDeviceEngine: EngineSpy(answering: draft)).reply(to: history, for: plan(level))

            XCTAssertEqual(reply.message.author, .jody(.cloud), "\(level)")
        }
    }

    func test_reply_retriesInCloud_whenTheOnDeviceMessageRepeatsItself() async throws {
        let repeated = String(repeating: "¿Cómo fue tu día hoy? ", count: 20)
        let repeatedDrafts: [(Level, any Sendable)] = [
            (.beginner, BeginnerChatDraft(message: repeated, phraseToTry: "Sí, todos los días")),
            (.intermediate, IntermediateChatDraft(message: repeated, translation: "How was your day today?")),
            (.advanced, AdvancedChatDraft(message: repeated))
        ]

        for (level, draft) in repeatedDrafts {
            let reply = try await makeReplier(onDeviceEngine: EngineSpy(answering: draft)).reply(to: history, for: plan(level))

            XCTAssertEqual(reply.message.author, .jody(.cloud), "\(level)")
        }
    }

    /// The cloud model holds a good draft for every level.
    private func makeReplier(onDeviceEngine: EngineSpy) -> HybridChatReplier {
        let cloudEngine = EngineSpy(answering: BeginnerChatDraft.sample)
        cloudEngine.otherAnswers = [IntermediateChatDraft.sample, AdvancedChatDraft.sample]
        return HybridChatReplier(generator: .make(onDeviceEngine: onDeviceEngine, cloudEngine: cloudEngine))
    }

    private func plan(_ level: Level) -> LearnerPlan {
        try! LearnerPlan(name: "Sarah", learningLanguage: .spanish, ownLanguage: .english, level: level, goals: [.travel])
    }
}

extension BeginnerChatDraft {
    static let sample = BeginnerChatDraft(
        message: "That sounds great! Do you go to the gym every day?",
        phraseToTry: "Sí, todos los días"
    )
}

extension IntermediateChatDraft {
    static let sample = IntermediateChatDraft(
        message: "¡Qué bien! ¿Vas al gimnasio todos los días?",
        translation: "That sounds great! Do you go to the gym every day?"
    )
}

extension AdvancedChatDraft {
    static let sample = AdvancedChatDraft(message: "¡Qué bien! ¿Vas al gimnasio todos los días?")
}
