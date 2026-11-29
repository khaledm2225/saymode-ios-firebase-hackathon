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
        XCTAssertEqual(engine.prompts, ["It is the morning for the learner. Start the chat."])
    }

    func test_reply_returnsJodysMessageAndTheFix() async throws {
        let engine = EngineSpy(answering: ReplyDraft.withMistake)

        let reply = try await makeReplier(onDeviceEngine: engine).reply(to: history, for: plan)

        XCTAssertEqual(reply.message.text, "¡Qué bien! ¿Vas al gimnasio todos los días?")
        XCTAssertEqual(reply.message.author, .jody(.onDevice))
        XCTAssertEqual(reply.fix, MistakeFix(wrote: "voy a el gimnasio", better: "voy al gimnasio", reason: "In Spanish, a + el (the) joins into al."))
    }

    func test_reply_hasNoFix_whenTheMessageHadNoMistake() async throws {
        let engine = EngineSpy(answering: ReplyDraft(mistake: "", correction: "", reason: "", reply: "¡Qué bien!"))

        let reply = try await makeReplier(onDeviceEngine: engine).reply(to: history, for: plan)

        XCTAssertNil(reply.fix)
    }

    func test_reply_hasNoFix_whenTheCorrectionIsTheSameWords() async throws {
        let engine = EngineSpy(answering: ReplyDraft(mistake: "voy", correction: "voy", reason: "", reply: "¡Qué bien!"))

        let reply = try await makeReplier(onDeviceEngine: engine).reply(to: history, for: plan)

        XCTAssertNil(reply.fix)
    }

    func test_reply_sendsTheChatInThePrompt_andTheRulesInTheInstructions() async throws {
        let engine = EngineSpy(answering: ReplyDraft.withMistake)

        _ = try await makeReplier(onDeviceEngine: engine).reply(to: history, for: plan)

        XCTAssertEqual(engine.prompts, [
            "The chat so far:\nJody: ¿Qué tal tu mañana?\nLearner: Hoy voy a el gimnasio.\nWrite Jody's next message."
        ])
        XCTAssertFalse(engine.instructions[0].contains("gimnasio"))
        XCTAssertTrue(engine.instructions[0].contains("The learner's name is Sarah."))
    }

    func test_reply_retriesInCloud_whenTheOnDeviceReplyIsEmpty() async throws {
        let engine = EngineSpy(answering: ReplyDraft(mistake: "", correction: "", reason: "", reply: " "))

        let reply = try await makeReplier(onDeviceEngine: engine).reply(to: history, for: plan)

        XCTAssertEqual(reply.message.author, .jody(.cloud))
    }

    private func makeReplier(onDeviceEngine: EngineSpy) -> HybridChatReplier {
        HybridChatReplier(generator: .make(onDeviceEngine: onDeviceEngine, cloudEngine: EngineSpy(answering: ReplyDraft.withMistake)))
    }
}

extension ReplyDraft {
    static let withMistake = ReplyDraft(
        mistake: "voy a el gimnasio",
        correction: "voy al gimnasio",
        reason: "In Spanish, a + el (the) joins into al.",
        reply: "¡Qué bien! ¿Vas al gimnasio todos los días?"
    )
}
