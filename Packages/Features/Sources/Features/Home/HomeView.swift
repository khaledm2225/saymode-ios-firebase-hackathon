import DesignSystem
import Domain
import SwiftUI

/// Home: the greeting, one card per feature, and the user's progress.
struct HomeView: View {
    let plan: LearnerPlan
    let onOpen: (HomeRoute) -> Void
    @State private var dayPart = DayPart(date: .now)

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DSMetrics.Spacing.md) {
                header
                FeatureCard(
                    icon: .fix,
                    tileFill: .bubblegum,
                    title: .features("fix.title"),
                    subtitle: .features("home.fix.body")
                ) {
                    onOpen(.fixSentence)
                }
                FeatureCard(
                    icon: .word,
                    tileFill: .sun,
                    title: .features("word.title"),
                    subtitle: .features("home.word.body")
                ) {
                    onOpen(.explainWord)
                }
                progress
            }
            .padding(DSMetrics.Spacing.lg)
        }
        .dsGround()
        .toolbar(.hidden, for: .navigationBar)
        .onAppear { dayPart = DayPart(date: .now) }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: DSMetrics.Spacing.xxs) {
            Text(.features("home.title"))
                .dsFont(.display)
                .foregroundStyle(.ds(.text))
                .accessibilityAddTraits(.isHeader)
            Text(dayPart.greeting(for: plan.name))
                .dsFont(.calloutStrong)
                .foregroundStyle(.ds(.muted))
        }
        .padding(.bottom, DSMetrics.Spacing.xs)
    }

    private var progress: some View {
        VStack(alignment: .leading, spacing: DSMetrics.Spacing.sm) {
            Text(.features("home.progress.title"))
                .dsFont(.heading)
                .foregroundStyle(.ds(.text))
                .accessibilityAddTraits(.isHeader)
            DSStaticCard {
                Text(.features("home.progress.empty"))
                    .dsFont(.callout)
                    .foregroundStyle(.ds(.muted))
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(.top, DSMetrics.Spacing.xs)
    }
}

/// A full width card that opens one feature: an icon tile, a title, one line about it and an arrow.
struct FeatureCard: View {
    let icon: DSIcon
    let tileFill: DSColor
    let title: LocalizedStringResource
    let subtitle: LocalizedStringResource
    let action: () -> Void
    @ScaledMetric(relativeTo: .body) private var arrowSize = 20

    var body: some View {
        Button(action: action) {
            HStack(spacing: DSMetrics.Spacing.sm) {
                DSIconTile(icon, fill: tileFill)
                VStack(alignment: .leading, spacing: DSMetrics.Spacing.xxs) {
                    Text(title)
                        .dsFont(.heading)
                        .foregroundStyle(.ds(.text))
                    Text(subtitle)
                        .dsFont(.callout)
                        .foregroundStyle(.ds(.muted))
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: DSMetrics.Spacing.xs)
                DSIconView(.arrow, size: arrowSize)
                    .foregroundStyle(.ds(.text))
            }
        }
        .buttonStyle(.card())
    }
}
