import XCTest
import Domain
@testable import ExplainWordFeature

@MainActor
final class ExplainWordViewModelTests: XCTestCase {
    private let explainer = WordExplainerSpy()
    private let consent = CloudConsentSpy()

    func test_canExplain_isFalse_untilTheUserWritesAWord() {
        let viewModel = makeViewModel()
        XCTAssertFalse(viewModel.canExplain)

        viewModel.word = "madrugar"
        XCTAssertTrue(viewModel.canExplain)
    }

    func test_explain_showsTheExplanation() async {
        let viewModel = makeViewModel(writing: "madrugar")

        await viewModel.explain()

        XCTAssertEqual(viewModel.phase, .explained(.sample))
        XCTAssertEqual(explainer.requests, [
            WordRequest(word: "madrugar", learningLanguage: .spanish, ownLanguage: .english)
        ])
    }

    func test_explain_asksForCloudPermission_whenOnlyTheCloudCanAnswer() async {
        explainer.result = .failure(AnswerError.cloudPermissionNeeded)
        let viewModel = makeViewModel(writing: "madrugar")

        await viewModel.explain()

        XCTAssertTrue(viewModel.isAskingForCloudPermission)
        XCTAssertEqual(viewModel.phase, .writing)
    }

    func test_allowCloud_savesTheChoiceAndExplainsAgain() async {
        explainer.result = .failure(AnswerError.cloudPermissionNeeded)
        let viewModel = makeViewModel(writing: "madrugar")
        await viewModel.explain()
        explainer.result = .success(.sample)

        await viewModel.allowCloud()

        XCTAssertTrue(consent.isCloudAllowed)
        XCTAssertEqual(viewModel.phase, .explained(.sample))
    }

    func test_explain_showsWordTooLong_whenTheWordIsOverTheLimit() async {
        let viewModel = makeViewModel(writing: String(repeating: "a", count: ExplainWordUseCase.maxWordLength + 1))

        await viewModel.explain()

        XCTAssertEqual(viewModel.phase, .failed(.wordTooLong))
    }

    func test_explain_showsCouldNotExplain_whenTheModelFails() async {
        explainer.result = .failure(SampleError())
        let viewModel = makeViewModel(writing: "madrugar")

        await viewModel.explain()

        XCTAssertEqual(viewModel.phase, .failed(.couldNotExplain))
    }

    private func makeViewModel(writing word: String = "") -> ExplainWordViewModel {
        let viewModel = ExplainWordViewModel(
            useCase: ExplainWordUseCase(explainer: explainer),
            consent: consent,
            learningLanguage: .spanish,
            ownLanguage: .english
        )
        viewModel.word = word
        return viewModel
    }
}
