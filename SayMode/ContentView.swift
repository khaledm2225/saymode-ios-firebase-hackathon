import Domain
import Features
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
                NavigationStack {
                    FixSentenceView(viewModel: root.makeFixSentenceViewModel(for: plan), onBack: {})
                }
            }
        }
        .task { await coordinator.start() }
    }
}
