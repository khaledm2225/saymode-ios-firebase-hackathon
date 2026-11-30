import ChatFeature
import DesignSystem
import Domain
import HomeFeature
import SettingsFeature
import SwiftUI

/// The app after onboarding: Apple's tab bar with Home and Settings.
/// The app builds the screen for each pushed route.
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
                    HomeTab(plan: plan, chat: chat, progress: progress, coordinator: coordinator)
                        .navigationDestination(for: HomeRoute.self) { route in
                            destination(route, coordinator)
                        }
                }
            } label: {
                Label { Text(.catalog("tab.home")) } icon: { DSTabIcon.home.image }
            }
            Tab {
                SettingsView(viewModel: settings, privacyPolicyURL: privacyPolicyURL)
            } label: {
                Label { Text(.catalog("tab.settings")) } icon: { DSTabIcon.settings.image }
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

/// Home with Jody's latest message on its chat card.
/// It reads the chat in its own body, so a new message redraws Home only and the tab bar stays as it is.
private struct HomeTab: View {
    let plan: LearnerPlan
    let chat: ChatViewModel
    let progress: ProgressViewModel
    let coordinator: HomeCoordinator

    var body: some View {
        HomeView(plan: plan, latestJodyMessage: chat.latestJodyMessage, progress: progress,
                 onOpenChat: coordinator.openChat, onOpen: coordinator.open)
    }
}
