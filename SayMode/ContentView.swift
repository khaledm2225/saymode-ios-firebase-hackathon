import AppFlow
import Domain
import ExplainWordFeature
import FixSentenceFeature
import HomeFeature
import OnboardingFeature
import SwiftUI

/// Shows the stage the app coordinator picked: loading, onboarding or Home.
struct ContentView: View {
    let root: CompositionRoot
    @State private var coordinator: AppCoordinator

    init(root: CompositionRoot) {
        self.root = root
        _coordinator = State(initialValue: root.makeAppCoordinator())
    }

    var body: some View {
        Group {
            switch coordinator.stage {
            case .loading:
                LoadingView()
            case .couldNotLoad:
                CouldNotLoadView { Task { await coordinator.start() } }
            case .onboarding:
                OnboardingView(coordinator: root.makeOnboardingCoordinator(onFinished: coordinator.finishOnboarding))
            case .home(let plan):
                MainTabView(plan: plan, privacyPolicyURL: CompositionRoot.privacyPolicyURL, chat: root.makeChatViewModel(for: plan),
                            progress: root.makeProgressViewModel(for: plan),
                            settings: root.makeSettingsViewModel(onDeleted: coordinator.dataDeleted), coordinator: HomeCoordinator()) { route, home in
                    switch route {
                    case .fixSentence:
                        FixSentenceView(viewModel: root.makeFixSentenceViewModel(for: plan), onBack: home.goBack)
                    case .explainWord:
                        ExplainWordView(viewModel: root.makeExplainWordViewModel(for: plan), onBack: home.goBack)
                    }
                }
            }
        }
        .task { await coordinator.start() }
    }
}
