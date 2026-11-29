import DesignSystem
import Domain
import SwiftUI

/// The app after onboarding: Apple's tab bar with Home and Settings.
/// The app builds the screen for each route, so this view knows no view model.
public struct MainTabView<Destination: View>: View {
    private let plan: LearnerPlan
    private let privacyPolicyURL: URL
    @State private var coordinator: HomeCoordinator
    private let destination: (HomeRoute, HomeCoordinator) -> Destination

    public init(plan: LearnerPlan, privacyPolicyURL: URL, coordinator: HomeCoordinator,
                @ViewBuilder destination: @escaping (HomeRoute, HomeCoordinator) -> Destination) {
        self.plan = plan
        self.privacyPolicyURL = privacyPolicyURL
        _coordinator = State(initialValue: coordinator)
        self.destination = destination
    }

    public var body: some View {
        TabView {
            Tab {
                NavigationStack(path: $coordinator.path) {
                    HomeView(plan: plan, onOpen: coordinator.open)
                        .navigationDestination(for: HomeRoute.self) { route in
                            destination(route, coordinator)
                        }
                }
            } label: {
                Label { Text(.features("tab.home")) } icon: { DSTabIcon.home.image }
            }
            Tab {
                SettingsView(privacyPolicyURL: privacyPolicyURL)
            } label: {
                Label { Text(.features("tab.settings")) } icon: { DSTabIcon.settings.image }
            }
        }
        .tint(.ds(.text))
    }
}
