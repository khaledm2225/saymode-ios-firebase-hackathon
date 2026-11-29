import XCTest
import Domain

@MainActor
final class ChatWithJodyUseCaseTests: XCTestCase {
    private let replier = ChatReplierSpy()
    private let plan = try! LearnerPlan(name: "Sarah", learningLanguage: .spanish, ownLanguage: .english, level: .beginner, goals: [.travel])

    func test_start_asksJodyForHerOpeningMessage() async throws {
        let message = try await makeUseCase().start(for: plan, dayPart: .morning)

        XCTAssertEqual(message, replier.opening)
        XCTAssertEqual(replier.openingDayParts, [.morning])
    }

    func test_message_trimsTheUsersText() throws {
        let message = try makeUseCase().message(from: "  Hola Jody \n")

        XCTAssertEqual(message.text, "Hola Jody")
        XCTAssertEqual(message.author, .user)
    }

    func test_message_throwsEmptyMessage_whenTheTextIsBlank() {
        XCTAssertThrowsError(try makeUseCase().message(from: "  ")) { error in
            XCTAssertEqual(error as? ChatError, .emptyMessage)
        }
    }

    func test_message_throwsMessageTooLong_whenTheTextIsOverTheLimit() {
        let longText = String(repeating: "a", count: ChatWithJodyUseCase.maxMessageLength + 1)

        XCTAssertThrowsError(try makeUseCase().message(from: longText)) { error in
            XCTAssertEqual(error as? ChatError, .messageTooLong)
        }
    }

    func test_reply_sendsOnlyTheLatestMessages() async throws {
        let history = (1...12).map { ChatMessage(author: .user, text: "Message \($0)") }

        _ = try await makeUseCase().reply(to: history, for: plan)

        XCTAssertEqual(replier.histories.first?.map(\.text), (5...12).map { "Message \($0)" })
    }

    private func makeUseCase() -> ChatWithJodyUseCase {
        ChatWithJodyUseCase(replier: replier)
    }
}

final class DayPartTests: XCTestCase {
    func test_init_isMorning_from5To11() {
        XCTAssertEqual(DayPart(hour: 5), .morning)
        XCTAssertEqual(DayPart(hour: 11), .morning)
    }

    func test_init_isAfternoon_from12To16() {
        XCTAssertEqual(DayPart(hour: 12), .afternoon)
        XCTAssertEqual(DayPart(hour: 16), .afternoon)
    }

    func test_init_isEvening_from17To4() {
        XCTAssertEqual(DayPart(hour: 17), .evening)
        XCTAssertEqual(DayPart(hour: 23), .evening)
        XCTAssertEqual(DayPart(hour: 0), .evening)
        XCTAssertEqual(DayPart(hour: 4), .evening)
    }
}

@MainActor
final class ChatReplierSpy: ChatReplying {
    let opening = ChatMessage(author: .jody(.onDevice), text: "¿Qué tal tu mañana?")
    private(set) var openingDayParts: [DayPart] = []
    private(set) var histories: [[ChatMessage]] = []

    func openingMessage(for plan: LearnerPlan, dayPart: DayPart) async throws -> ChatMessage {
        openingDayParts.append(dayPart)
        return opening
    }

    func reply(to history: [ChatMessage], for plan: LearnerPlan) async throws -> JodyReply {
        histories.append(history)
        return JodyReply(message: ChatMessage(author: .jody(.onDevice), text: "¡Qué bien!"), fix: nil)
    }
}
