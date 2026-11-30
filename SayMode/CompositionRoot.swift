import AIKit
import AppFlow
import ChatFeature
import Domain
import ExplainWordFeature
import FixSentenceFeature
import Foundation
import FirebaseKit
import HomeFeature
import OnboardingFeature
import SettingsFeature
import SpeechKit

/// The one place that creates the real parts of the app and connects them.
/// Screens get what they need from here and never build a dependency themselves.
@MainActor
struct CompositionRoot {
    static let privacyPolicyURL = URL(string: "https://saymode.pages.dev/privacy")!

    private let consent: any CloudConsent = UserDefaultsCloudConsent()
    private let planStore: any LearnerPlanStoring
    private let progressStore: any ProgressStoring
    private let account: any UserAccount
    private let tutorAI: TutorAI
    private let speaker: any MessageSpeaking = SystemVoiceSpeaker()

    init() {
        #if DEBUG
        let localPlanStore = LocalLearnerPlanStore.requested()
        planStore = localPlanStore ?? FirestoreLearnerPlanStore()
        progressStore = localPlanStore == nil ? FirestoreProgressStore() : LocalProgressStore()
        account = localPlanStore == nil ? FirebaseUserAccount() : LocalUserAccount()
        #else
        planStore = FirestoreLearnerPlanStore()
        progressStore = FirestoreProgressStore()
        account = FirebaseUserAccount()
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
        ChatViewModel(useCase: ChatWithJodyUseCase(replier: tutorAI.chatReplier), consent: consent, speaker: speaker, plan: plan)
    }

    func makeProgressViewModel(for plan: LearnerPlan) -> ProgressViewModel {
        ProgressViewModel(
            useCase: SummarizeProgressUseCase(summarizer: tutorAI.progressSummarizer, store: progressStore),
            plan: plan
        )
    }

    func makeSettingsViewModel(onDeleted: @escaping () -> Void) -> SettingsViewModel {
        SettingsViewModel(
            useCase: DeleteMyDataUseCase(planStore: planStore, progressStore: progressStore, account: account, consent: consent),
            onDeleted: onDeleted
        )
    }
}
