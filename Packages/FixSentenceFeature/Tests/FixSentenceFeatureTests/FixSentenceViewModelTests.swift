import XCTest
import Domain
@testable import FixSentenceFeature

@MainActor
final class FixSentenceViewModelTests: XCTestCase {
    private let fixer = SentenceFixerSpy()
    private let consent = CloudConsentSpy()

    func test_canFix_isFalse_untilTheUserWritesSomething() {
        let viewModel = makeViewModel()
        XCTAssertFalse(viewModel.canFix)

        viewModel.sentence = "  "
        XCTAssertFalse(viewModel.canFix)

        viewModel.sentence = "voy a el gimnasio"
        XCTAssertTrue(viewModel.canFix)
    }

    func test_fix_showsTheFix() async {
        let viewModel = makeViewModel(writing: "voy a el gimnasio")

        await viewModel.fix()

        XCTAssertEqual(viewModel.phase, .fixed(.sample))
    }

    func test_fix_asksInTheUsersLanguages() async {
        let viewModel = makeViewModel(writing: "voy a el gimnasio")

        await viewModel.fix()

        XCTAssertEqual(fixer.requests, [
            FixRequest(sentence: "voy a el gimnasio", learningLanguage: .spanish, ownLanguage: .english)
        ])
    }

    func test_fix_asksForCloudPermission_whenOnlyTheCloudCanAnswer() async {
        fixer.result = .failure(AnswerError.cloudPermissionNeeded)
        let viewModel = makeViewModel(writing: "voy a el gimnasio")

        await viewModel.fix()

        XCTAssertTrue(viewModel.isAskingForCloudPermission)
        XCTAssertEqual(viewModel.phase, .writing)
    }

    func test_allowCloud_savesTheChoiceAndFixesAgain() async {
        fixer.result = .failure(AnswerError.cloudPermissionNeeded)
        let viewModel = makeViewModel(writing: "voy a el gimnasio")
        await viewModel.fix()
        fixer.result = .success(.sample)

        await viewModel.allowCloud()

        XCTAssertTrue(consent.isCloudAllowed)
        XCTAssertFalse(viewModel.isAskingForCloudPermission)
        XCTAssertEqual(viewModel.phase, .fixed(.sample))
        XCTAssertEqual(fixer.requests.count, 2)
    }

    func test_declineCloud_closesTheQuestionWithoutSavingAYes() async {
        fixer.result = .failure(AnswerError.cloudPermissionNeeded)
        let viewModel = makeViewModel(writing: "voy a el gimnasio")
        await viewModel.fix()

        viewModel.declineCloud()

        XCTAssertFalse(consent.isCloudAllowed)
        XCTAssertFalse(viewModel.isAskingForCloudPermission)
    }

    func test_fix_showsSentenceTooLong_whenTheSentenceIsOverTheLimit() async {
        let viewModel = makeViewModel(writing: String(repeating: "a", count: FixSentenceUseCase.maxSentenceLength + 1))

        await viewModel.fix()

        XCTAssertEqual(viewModel.phase, .failed(.sentenceTooLong))
        XCTAssertTrue(fixer.requests.isEmpty)
    }

    func test_fix_showsCouldNotFix_whenTheModelFails() async {
        fixer.result = .failure(SampleError())
        let viewModel = makeViewModel(writing: "voy a el gimnasio")

        await viewModel.fix()

        XCTAssertEqual(viewModel.phase, .failed(.couldNotFix))
    }

    private func makeViewModel(writing sentence: String = "") -> FixSentenceViewModel {
        let viewModel = FixSentenceViewModel(
            useCase: FixSentenceUseCase(fixer: fixer),
            consent: consent,
            learningLanguage: .spanish,
            ownLanguage: .english
        )
        viewModel.sentence = sentence
        return viewModel
    }
}
