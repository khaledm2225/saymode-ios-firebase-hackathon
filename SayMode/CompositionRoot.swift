import AIKit
import Domain
import Features
import Foundation
import FirebaseKit

/// The one place that creates the real parts of the app and connects them.
/// Screens get what they need from here and never build a dependency themselves.
@MainActor
struct CompositionRoot {
    static let privacyPolicyURL = URL(string: "https://saymode.pages.dev/privacy")!

    private let consent: any CloudConsent = UserDefaultsCloudConsent()
    private let planStore: any LearnerPlanStoring
    private let tutorAI: TutorAI

    init() {
        #if DEBUG
        planStore = LocalLearnerPlanStore.requested() ?? FirestoreLearnerPlanStore()
        #else
        planStore = FirestoreLearnerPlanStore()
        #endif
        tutorAI = TutorAI(cloudModel: { try await CloudModel.gemini() }, consent: consent)
    }

    func makeAppCoordinator() -> AppCoordinator {
        AppCoordinator(planStore: planStore)
    }

    func makeOnboardingCoordinator(onFinished: @escaping (LearnerPlan) -> Void) -> OnboardingCoordinator {
        OnboardingCoordinator(viewModel: OnboardingViewModel(planStore: planStore), onFinished: onFinished)
    }

    func makeFixSentenceViewModel(for plan: LearnerPlan) -> FixSentenceViewModel {
        FixSentenceViewModel(
            useCase: FixSentenceUseCase(fixer: tutorAI.sentenceFixer),
            consent: consent,
            learningLanguage: plan.learningLanguage,
            ownLanguage: plan.ownLanguage
        )
    }

    func makeExplainWordViewModel(for plan: LearnerPlan) -> ExplainWordViewModel {
        ExplainWordViewModel(
            useCase: ExplainWordUseCase(explainer: tutorAI.wordExplainer),
            consent: consent,
            learningLanguage: plan.learningLanguage,
            ownLanguage: plan.ownLanguage
        )
    }

    func makeChatViewModel(for plan: LearnerPlan) -> ChatViewModel {
        ChatViewModel(useCase: ChatWithJodyUseCase(replier: tutorAI.chatReplier), consent: consent, plan: plan)
    }
}
