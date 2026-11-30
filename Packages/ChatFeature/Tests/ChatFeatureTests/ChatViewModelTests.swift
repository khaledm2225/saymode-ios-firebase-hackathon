import XCTest
import Domain
@testable import ChatFeature

@MainActor
final class ChatViewModelTests: XCTestCase {
    private let replier = ChatReplierSpy()
    private let consent = CloudConsentSpy()
    private let speaker = MessageSpeakerSpy()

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

    func test_toggleReading_readsTheMessageAloud_eachPartWithTheVoiceOfItsLanguage() async {
        let viewModel = makeViewModel()

        let reading = await startReading(.jodyToBeginner, with: viewModel)

        XCTAssertEqual(viewModel.speakingMessageID, ChatMessage.jodyToBeginner.id)
        XCTAssertEqual(speaker.readings, [[
            SpokenPassage(text: "How is your morning going?", language: .english),
            SpokenPassage(text: "Say it in Spanish", language: .english),
            SpokenPassage(text: "Muy bien, gracias", language: .spanish)
        ]])
        await finish(reading)
    }

    func test_toggleReading_stopsTheReading_whenTheMessageIsBeingRead() async {
        let viewModel = makeViewModel()
        let reading = await startReading(.jodyToBeginner, with: viewModel)

        await viewModel.toggleReading(of: .jodyToBeginner)
        await reading.value

        XCTAssertNil(viewModel.speakingMessageID)
        XCTAssertFalse(speaker.isReading)
        XCTAssertEqual(speaker.readings.count, 1)
    }

    func test_toggleReading_ofAnotherMessage_stopsTheFirstAndReadsTheNewOne() async {
        let viewModel = makeViewModel()
        let firstReading = await startReading(.jodyToBeginner, with: viewModel)

        let secondReading = await startReading(.jodyOpening, with: viewModel)
        await firstReading.value

        XCTAssertEqual(viewModel.speakingMessageID, ChatMessage.jodyOpening.id)
        XCTAssertEqual(speaker.readings.last?.map(\.text), ["¿Qué tal tu mañana?"])
        await finish(secondReading)
    }

    func test_toggleReading_keepsReading_whenTheSameMessageWasStoppedAndStartedAgain() async {
        let viewModel = makeViewModel()
        let stoppedReading = await startReading(.jodyToBeginner, with: viewModel)
        await viewModel.toggleReading(of: .jodyToBeginner)

        let newReading = await startReading(.jodyToBeginner, with: viewModel)
        await stoppedReading.value

        XCTAssertEqual(viewModel.speakingMessageID, ChatMessage.jodyToBeginner.id)
        await finish(newReading)
    }

    func test_speakingMessageID_isNil_afterTheReadingEndsByItself() async {
        let viewModel = makeViewModel()
        let reading = await startReading(.jodyToBeginner, with: viewModel)

        speaker.finishReading()
        await reading.value

        XCTAssertNil(viewModel.speakingMessageID)
    }

    func test_chatClosed_stopsTheReading() async {
        let viewModel = makeViewModel()
        let reading = await startReading(.jodyToBeginner, with: viewModel)

        viewModel.chatClosed()
        await reading.value

        XCTAssertNil(viewModel.speakingMessageID)
        XCTAssertFalse(speaker.isReading)
    }

    func test_canReadAloud_isTrue_whenEveryLanguageOfTheMessageHasAVoice() {
        XCTAssertTrue(makeViewModel().canReadAloud(.jodyToBeginner))
    }

    func test_canReadAloud_isFalse_whenALanguageOfTheMessageHasNoVoice() {
        speaker.languagesWithoutVoice = [.spanish]

        XCTAssertFalse(makeViewModel().canReadAloud(.jodyToBeginner))
    }

    func test_toggleReading_readsNothing_whenALanguageOfTheMessageHasNoVoice() async {
        speaker.languagesWithoutVoice = [.spanish]
        let viewModel = makeViewModel()

        await viewModel.toggleReading(of: .jodyToBeginner)

        XCTAssertNil(viewModel.speakingMessageID)
        XCTAssertEqual(speaker.readings, [])
    }

    private func makeViewModel() -> ChatViewModel {
        ChatViewModel(useCase: ChatWithJodyUseCase(replier: replier), consent: consent, speaker: speaker, plan: .sample)
    }

    /// Taps the speaker of a message and returns once the voice has it. The reading goes on until it is stopped or ended.
    private func startReading(_ message: ChatMessage, with viewModel: ChatViewModel) async -> Task<Void, Never> {
        let reading = Task { await viewModel.toggleReading(of: message) }
        await speaker.waitUntilAskedToRead()
        return reading
    }

    private func finish(_ reading: Task<Void, Never>) async {
        speaker.finishReading()
        await reading.value
    }

    private func makeOpenViewModel(writing draft: String) async -> ChatViewModel {
        let viewModel = makeViewModel()
        await viewModel.open()
        viewModel.draft = draft
        return viewModel
    }
}
