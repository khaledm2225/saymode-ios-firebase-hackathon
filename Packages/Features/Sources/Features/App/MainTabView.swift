import DesignSystem
import Domain
import SwiftUI

/// The app after onboarding: Apple's tab bar with Home and Settings.
/// The app builds the screen for each route, so this view knows no view model.
public struct MainTabView<Destination: View>: View {
    private let plan: LearnerPlan
    private let privacyPolicyURL: URL
    @State private var chat: ChatViewModel
    @State private var progress: ProgressViewModel
    private let settings: SettingsViewModel
    @State private var coordinator: HomeCoordinator
    private let destination: (HomeRoute, HomeCoordinator) -> Destination

    public init(plan: LearnerPlan, privacyPolicyURL: URL, chat: ChatViewModel, progress: ProgressViewModel,
                settings: SettingsViewModel,
                coordinator: HomeCoordinator,
                @ViewBuilder destination: @escaping (HomeRoute, HomeCoordinator) -> Destination) {
        self.plan = plan
        self.privacyPolicyURL = privacyPolicyURL
        _chat = State(initialValue: chat)
        _progress = State(initialValue: progress)
        self.settings = settings
        _coordinator = State(initialValue: coordinator)
        self.destination = destination
    }

    public var body: some View {
        TabView {
            Tab {
                NavigationStack(path: $coordinator.path) {
                    HomeView(plan: plan, chat: chat, progress: progress, onOpenChat: coordinator.openChat, onOpen: coordinator.open)
                        .navigationDestination(for: HomeRoute.self) { route in
                            destination(route, coordinator)
                        }
                }
            } label: {
                Label { Text(.features("tab.home")) } icon: { DSTabIcon.home.image }
            }
            Tab {
                SettingsView(viewModel: settings, privacyPolicyURL: privacyPolicyURL)
            } label: {
                Label { Text(.features("tab.settings")) } icon: { DSTabIcon.settings.image }
            }
        }
        .tint(.ds(.text))
        .fullScreenCover(isPresented: $coordinator.isChatOpen, onDismiss: summarizeChat) {
            ChatView(viewModel: chat, onClose: coordinator.closeChat)
        }
    }

    /// Jody sums up the chat once it is closed.
    private func summarizeChat() {
        Task { await progress.chatClosed(with: chat.recap) }
    }
}
