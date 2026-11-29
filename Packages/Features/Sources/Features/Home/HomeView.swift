import DesignSystem
import Domain
import SwiftUI

/// Home: the greeting, one card per feature, and the user's progress.
struct HomeView: View {
    let plan: LearnerPlan
    let chat: ChatViewModel
    let progress: ProgressViewModel
    let onOpenChat: () -> Void
    let onOpen: (HomeRoute) -> Void
    @State private var dayPart = DayPart(date: .now)

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DSMetrics.Spacing.md) {
                header
                chatCard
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
                progressSection
            }
            .padding(DSMetrics.Spacing.lg)
        }
        .dsGround()
        .toolbar(.hidden, for: .navigationBar)
        .onAppear { dayPart = DayPart(date: .now) }
        .task { await progress.load() }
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

    /// Before the chat starts the card shows a ready question. After that it shows Jody's latest message.
    @ViewBuilder
    private var chatCard: some View {
        let languageName = String(localized: plan.learningLanguage.name)
        if let message = chat.latestJodyMessage, case .jody(let source) = message.author {
            ChatCard(question: message.text, subtitle: .features("home.chat.body.reply \(languageName)"),
                     source: source, action: onOpenChat)
        } else {
            ChatCard(question: ChatOpener.question(in: plan.learningLanguage, at: dayPart),
                     subtitle: dayPart.chatInvitation(in: languageName), source: nil, action: onOpenChat)
        }
    }

    private var progressSection: some View {
        VStack(alignment: .leading, spacing: DSMetrics.Spacing.sm) {
            Text(.features("home.progress.title"))
                .dsFont(.heading)
                .foregroundStyle(.ds(.text))
                .accessibilityAddTraits(.isHeader)
            DSStaticCard {
                VStack(alignment: .leading, spacing: DSMetrics.Spacing.xs) {
                    if progress.isWriting {
                        TypingDots()
                        Text(.features("home.progress.writing"))
                            .dsFont(.callout)
                            .foregroundStyle(.ds(.muted))
                    } else if let summary = progress.summary {
                        HStack {
                            Text(summary.addedAt, format: .dateTime.day().month(.abbreviated).year())
                                .dsFont(.caption)
                                .foregroundStyle(.ds(.muted))
                            Spacer()
                            SourceBadge(source: summary.source)
                        }
                        Text(verbatim: summary.text)
                            .dsFont(.calloutStrong)
                            .foregroundStyle(.ds(.text))
                    } else {
                        Text(.features("home.progress.empty"))
                            .dsFont(.callout)
                            .foregroundStyle(.ds(.muted))
                    }
                    if progress.didFailToSave {
                        FailureLine(text: .features("home.progress.error"))
                    }
                }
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
