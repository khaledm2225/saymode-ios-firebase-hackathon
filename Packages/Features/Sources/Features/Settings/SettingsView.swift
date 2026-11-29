import DesignSystem
import SwiftUI

/// Settings: a short list. Each row is a button.
struct SettingsView: View {
    @State var viewModel: SettingsViewModel
    let privacyPolicyURL: URL
    @Environment(\.openURL) private var openURL

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DSMetrics.Spacing.md) {
                Text(.features("settings.title"))
                    .dsFont(.display)
                    .foregroundStyle(.ds(.text))
                    .accessibilityAddTraits(.isHeader)
                    .padding(.bottom, DSMetrics.Spacing.xs)
                FeatureCard(
                    icon: .lock,
                    tileFill: .sun,
                    title: .features("settings.privacy.title"),
                    subtitle: .features("settings.privacy.body")
                ) {
                    openURL(privacyPolicyURL)
                }
                FeatureCard(
                    icon: .x,
                    tileFill: .bubblegum,
                    title: .features("settings.delete.title"),
                    subtitle: .features("settings.delete.body"),
                    action: viewModel.askToDelete
                )
                .disabled(viewModel.isDeleting)
                if viewModel.isDeleting {
                    TypingDots()
                }
                if viewModel.didFailToDelete {
                    FailureLine(text: .features("settings.delete.error"))
                }
            }
            .padding(DSMetrics.Spacing.lg)
            .dsReadableWidth()
        }
        .dsGround()
        .alert(Text(.features("settings.delete.alert.title")), isPresented: $viewModel.isConfirmingDelete) {
            Button(role: .destructive) {
                Task { await viewModel.deleteMyData() }
            } label: {
                Text(.features("settings.delete.alert.confirm"))
            }
            Button(role: .cancel) {} label: {
                Text(.features("settings.delete.alert.cancel"))
            }
        } message: {
            Text(.features("settings.delete.alert.message"))
        }
    }
}
