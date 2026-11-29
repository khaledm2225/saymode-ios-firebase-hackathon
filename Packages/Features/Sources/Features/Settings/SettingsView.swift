import DesignSystem
import SwiftUI

/// Settings: a short list. Each row is a button.
struct SettingsView: View {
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
            }
            .padding(DSMetrics.Spacing.lg)
        }
        .dsGround()
    }
}
