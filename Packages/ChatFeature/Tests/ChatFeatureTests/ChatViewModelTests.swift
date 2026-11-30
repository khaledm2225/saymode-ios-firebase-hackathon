import XCTest
import Domain
@testable import ChatFeature

@MainActor
final class ChatViewModelTests: XCTestCase {
    private let replier = ChatReplierSpy()
    private let consent = CloudConsentSpy()

    func test_open_showsJodysOpeningMessage() async {
        let viewModel = makeViewModel()

        await viewModel.open()

        XCTAssertEqual(viewModel.entries, [.message(.jodyOpening)])
        XCTAssertFalse(viewModel.isJodyTyping)
    }

    func test_open_keepsThePhraseToTry_thatCameWithJodysOpeningMessage() async {
        replier.opening = .success(ChatMessage(author: .jody(.onDevice), text: "How is your morning going?", phraseToTry: "Muy bien, gracias"))
        let viewModel = makeViewModel()

        await viewModel.open()

        XCTAssertEqual(viewModel.latestJodyMessage?.phraseToTry, "Muy bien, gracias")
    }

    func test_send_keepsTheTranslation_thatCameWithJodysReply() async {
        let message = ChatMessage(author: .jody(.cloud), text: "¿Vas al gimnasio todos los días?", translation: "Do you go to the gym every day?")
        replier.reply = .success(JodyReply(message: message, fix: nil))
        let viewModel = await makeOpenViewModel(writing: "Hoy voy al gimnasio.")

        await viewModel.send()

        XCTAssertEqual(viewModel.entries.last, .message(message))
        XCTAssertEqual(viewModel.latestJodyMessage?.translation, "Do you go to the gym every day?")
    }

    func test_open_doesNotStartAgain_whenTheChatHasMessages() async {
        let viewModel = makeViewModel()
        await viewModel.open()

        await viewModel.open()

        XCTAssertEqual(replier.openingCount, 1)
    }

    func test_canSend_isFalse_untilTheUserWritesSomething() async {
        let viewModel = makeViewModel()
        await viewModel.open()
        XCTAssertFalse(viewModel.canSend)

        viewModel.draft = "Hoy voy a el gimnasio."
        XCTAssertTrue(viewModel.canSend)
    }

    func test_send_addsTheUsersMessage_theFix_thenJodysReply() async {
        let viewModel = await makeOpenViewModel(writing: "Hoy voy a el gimnasio.")

        await viewModel.send()

        XCTAssertEqual(viewModel.entries.count, 4)
        XCTAssertEqual(viewModel.entries[1].message?.text, "Hoy voy a el gimnasio.")
        XCTAssertEqual(viewModel.entries[2].fix, JodyReply.sample.fix)
        XCTAssertEqual(viewModel.entries[3], .message(JodyReply.sample.message))
        XCTAssertEqual(viewModel.draft, "")
    }

    func test_send_sendsTheWholeChatToJody() async {
        let viewModel = await makeOpenViewModel(writing: "Hoy voy a el gimnasio.")

        await viewModel.send()

        XCTAssertEqual(replier.histories.first?.map(\.text), ["¿Qué tal tu mañana?", "Hoy voy a el gimnasio."])
    }

    func test_send_asksForCloudPermission_whenOnlyTheCloudCanAnswer() async {
        replier.reply = .failure(AnswerError.cloudPermissionNeeded)
        let viewModel = await makeOpenViewModel(writing: "Hola")

        await viewModel.send()

        XCTAssertTrue(viewModel.isAskingForCloudPermission)
        XCTAssertFalse(viewModel.isJodyTyping)
    }

    func test_allowCloud_savesTheChoice_andJodyAnswersTheWaitingMessage() async {
        replier.reply = .failure(AnswerError.cloudPermissionNeeded)
        let viewModel = await makeOpenViewModel(writing: "Hola")
        await viewModel.send()
        replier.reply = .success(.sample)

        await viewModel.allowCloud()

        XCTAssertTrue(consent.isCloudAllowed)
        XCTAssertEqual(viewModel.entries.last, .message(JodyReply.sample.message))
        XCTAssertEqual(viewModel.recap.userMessageCount, 1)
    }

    func test_cloudQuestionClosed_showsTheFailure_whenTheUserSwipedTheQuestionAway() async {
        replier.reply = .failure(AnswerError.cloudPermissionNeeded)
        let viewModel = await makeOpenViewModel(writing: "Hola")
        await viewModel.send()

        // A swipe only turns the sheet's binding off. No button was tapped.
        viewModel.isAskingForCloudPermission = false
        viewModel.cloudQuestionClosed()

        XCTAssertTrue(viewModel.didFailToAnswer)
    }

    func test_cloudQuestionClosed_showsNoFailure_whenTheUserAllowedTheCloud() async {
        replier.reply = .failure(AnswerError.cloudPermissionNeeded)
        let viewModel = await makeOpenViewModel(writing: "Hola")
        await viewModel.send()
        replier.reply = .success(.sample)
        await viewModel.allowCloud()

        viewModel.cloudQuestionClosed()

        XCTAssertFalse(viewModel.didFailToAnswer)
    }

    func test_send_showsTheFailure_andTryAgainGetsTheReply() async {
        replier.reply = .failure(SampleError())
        let viewModel = await makeOpenViewModel(writing: "Hola")
        await viewModel.send()
        XCTAssertTrue(viewModel.didFailToAnswer)
        replier.reply = .success(.sample)

        await viewModel.tryAgain()

        XCTAssertFalse(viewModel.didFailToAnswer)
        XCTAssertEqual(viewModel.entries.last, .message(JodyReply.sample.message))
    }

    func test_send_showsMessageTooLong_andKeepsTheDraft() async {
        let longText = String(repeating: "a", count: ChatWithJodyUseCase.maxMessageLength + 1)
        let viewModel = await makeOpenViewModel(writing: longText)

        await viewModel.send()

        XCTAssertTrue(viewModel.isDraftTooLong)
        XCTAssertEqual(viewModel.draft, longText)
        XCTAssertEqual(viewModel.recap.userMessageCount, 0)
    }

    func test_latestJodyMessage_isHerNewestMessage() async {
        let viewModel = await makeOpenViewModel(writing: "Hola")

        await viewModel.send()

        XCTAssertEqual(viewModel.latestJodyMessage, JodyReply.sample.message)
    }

    private func makeViewModel() -> ChatViewModel {
        ChatViewModel(useCase: ChatWithJodyUseCase(replier: replier), consent: consent, plan: .sample)
    }

    private func makeOpenViewModel(writing draft: String) async -> ChatViewModel {
        let viewModel = makeViewModel()
        await viewModel.open()
        viewModel.draft = draft
        return viewModel
    }
}
