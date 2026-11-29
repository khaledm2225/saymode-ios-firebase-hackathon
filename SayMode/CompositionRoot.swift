import AIKit
import Domain
import Features
import FirebaseKit

/// The one place that creates the real parts of the app and connects them.
/// Screens get what they need from here and never build a dependency themselves.
struct CompositionRoot {
    private let consent: any CloudConsent = UserDefaultsCloudConsent()
    private let tutorAI: TutorAI

    init() {
        tutorAI = TutorAI(cloudModel: { try await CloudModel.gemini() }, consent: consent)
    }

    func makeFixSentenceViewModel(learningLanguage: Language, ownLanguage: Language) -> FixSentenceViewModel {
        FixSentenceViewModel(
            useCase: FixSentenceUseCase(fixer: tutorAI.sentenceFixer),
            consent: consent,
            learningLanguage: learningLanguage,
            ownLanguage: ownLanguage
        )
    }
}
