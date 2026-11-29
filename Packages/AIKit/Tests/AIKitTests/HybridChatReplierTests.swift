import XCTest
import Domain
@testable import AIKit

@MainActor
final class HybridChatReplierTests: XCTestCase {
    private let plan = try! LearnerPlan(name: "Sarah", learningLanguage: .spanish, ownLanguage: .english, level: .beginner, goals: [.travel])
    private let history = [
        ChatMessage(author: .jody(.onDevice), text: "¿Qué tal tu mañana?"),
        ChatMessage(author: .user, text: "Hoy voy a el gimnasio.")
    ]

    func test_openingMessage_isJodysMessageWithItsSource() async throws {
        let engine = EngineSpy(answering: OpeningDraft(message: "¡Buenos días, Sarah! ¿Qué tal tu mañana?"))

        let message = try await makeReplier(onDeviceEngine: engine).openingMessage(for: plan, dayPart: .morning)

        XCTAssertEqual(message.text, "¡Buenos días, Sarah! ¿Qué tal tu mañana?")
        XCTAssertEqual(message.author, .jody(.onDevice))
        XCTAssertEqual(engine.prompts, ["Start the chat. Greet the learner and ask one question about their morning. Do not say what time it is."])
    }

    func test_reply_returnsJodysMessageAndTheFix() async throws {
        let engine = EngineSpy(answering: ReplyDraft.sample)
        engine.otherAnswers = [FixDraft.sample]

        let reply = try await makeReplier(onDeviceEngine: engine).reply(to: history, for: plan)

        XCTAssertEqual(reply.message.text, "¡Qué bien! ¿Vas al gimnasio todos los días?")
        XCTAssertEqual(reply.message.author, .jody(.onDevice))
        XCTAssertEqual(reply.fix, MistakeFix(wrote: "voy a el gimnasio", better: "voy al gimnasio", reason: "In Spanish, a + el (the) joins into al."))
    }

    func test_reply_hasNoFix_whenTheMessageHadNoMistake() async throws {
        let engine = EngineSpy(answering: ReplyDraft.sample)
        engine.otherAnswers = [FixDraft(correctedSentence: "Hoy voy al gimnasio.", mistake: "", reason: "")]

        let reply = try await makeReplier(onDeviceEngine: engine).reply(to: history, for: plan)

        XCTAssertNil(reply.fix)
    }

    func test_reply_stillComes_whenTheFixFails() async throws {
        let engine = EngineSpy(answering: ReplyDraft.sample)

        let reply = try await makeReplier(onDeviceEngine: engine).reply(to: history, for: plan)

        XCTAssertNil(reply.fix)
        XCTAssertEqual(reply.message.text, ReplyDraft.sample.reply)
    }

    func test_reply_sendsTheChatInThePrompt_andTheRulesInTheInstructions() async throws {
        let engine = EngineSpy(answering: ReplyDraft.sample)

        _ = try await makeReplier(onDeviceEngine: engine).reply(to: history, for: plan)

        let chatPrompt = "The chat so far:\nJody: ¿Qué tal tu mañana?\nLearner: Hoy voy a el gimnasio.\nWrite Jody's next message."
        XCTAssertTrue(engine.prompts.contains(chatPrompt))
        XCTAssertTrue(engine.instructions.allSatisfy { !$0.contains("gimnasio") })
        XCTAssertTrue(engine.instructions.contains { $0.contains("The learner's name is Sarah.") })
    }

    func test_reply_retriesInCloud_whenTheOnDeviceReplyIsEmpty() async throws {
        let engine = EngineSpy(answering: ReplyDraft(reply: " "))

        let reply = try await makeReplier(onDeviceEngine: engine).reply(to: history, for: plan)

        XCTAssertEqual(reply.message.author, .jody(.cloud))
    }

    func test_reply_retriesInCloud_whenTheOnDeviceReplyRepeatsItself() async throws {
        let engine = EngineSpy(answering: ReplyDraft(reply: String(repeating: "¿Cómo fue tu día hoy? ", count: 20)))

        let reply = try await makeReplier(onDeviceEngine: engine).reply(to: history, for: plan)

        XCTAssertEqual(reply.message.author, .jody(.cloud))
        XCTAssertEqual(reply.message.text, ReplyDraft.sample.reply)
    }

    func test_openingMessage_retriesInCloud_whenTheOnDeviceMessageRepeatsItself() async throws {
        let engine = EngineSpy(answering: OpeningDraft(message: String(repeating: "¡Hola! ", count: 80)))
        let cloudEngine = EngineSpy(answering: OpeningDraft(message: "¡Hola, Sarah! ¿Qué tal tu mañana?"))
        let replier = HybridChatReplier(generator: .make(onDeviceEngine: engine, cloudEngine: cloudEngine))

        let message = try await replier.openingMessage(for: plan, dayPart: .morning)

        XCTAssertEqual(message.author, .jody(.cloud))
    }

    private func makeReplier(onDeviceEngine: EngineSpy) -> HybridChatReplier {
        HybridChatReplier(generator: .make(onDeviceEngine: onDeviceEngine, cloudEngine: EngineSpy(answering: ReplyDraft.sample)))
    }
}

extension ReplyDraft {
    static let sample = ReplyDraft(reply: "¡Qué bien! ¿Vas al gimnasio todos los días?")
}
