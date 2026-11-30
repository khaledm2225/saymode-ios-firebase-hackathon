import DesignSystem
import SharedUI
import SwiftUI

/// Settings: a short list. Each row is a button.
public struct SettingsView: View {
    @State private var viewModel: SettingsViewModel
    private let privacyPolicyURL: URL
    @Environment(\.openURL) private var openURL

    public init(viewModel: SettingsViewModel, privacyPolicyURL: URL) {
        _viewModel = State(initialValue: viewModel)
        self.privacyPolicyURL = privacyPolicyURL
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DSMetrics.Spacing.md) {
                Text(.catalog("settings.title"))
                    .dsFont(.display)
                    .foregroundStyle(.ds(.text))
                    .accessibilityAddTraits(.isHeader)
                    .padding(.bottom, DSMetrics.Spacing.xs)
                FeatureCard(
                    icon: .lock,
                    tileFill: .sun,
                    title: .catalog("settings.privacy.title"),
                    subtitle: .catalog("settings.privacy.body")
                ) {
                    openURL(privacyPolicyURL)
                }
                FeatureCard(
                    icon: .x,
                    tileFill: .bubblegum,
                    title: .catalog("settings.delete.title"),
                    subtitle: .catalog("settings.delete.body"),
                    action: viewModel.askToDelete
                )
                .disabled(viewModel.isDeleting)
                if viewModel.isDeleting {
                    TypingDots()
                }
                if viewModel.didFailToDelete {
                    FailureLine(text: .catalog("settings.delete.error"))
                }
            }
            .padding(DSMetrics.Spacing.lg)
            .dsReadableWidth()
        }
        .dsGround()
        .alert(Text(.catalog("settings.delete.alert.title")), isPresented: $viewModel.isConfirmingDelete) {
            Button(role: .destructive) {
                Task { await viewModel.deleteMyData() }
            } label: {
                Text(.catalog("settings.delete.alert.confirm"))
            }
            Button(role: .cancel) {} label: {
                Text(.catalog("settings.delete.alert.cancel"))
            }
        } message: {
            Text(.catalog("settings.delete.alert.message"))
        }
    }
}
