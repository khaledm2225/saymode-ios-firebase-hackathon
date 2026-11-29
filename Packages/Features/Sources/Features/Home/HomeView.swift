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
            .dsReadableWidth()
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
            ChatCard(question: message.text, questionLineLimit: ChatCard.replyPreviewLines,
                     subtitle: .features("home.chat.body.reply \(languageName)"),
                     source: source, action: onOpenChat)
        } else {
            ChatCard(question: ChatOpener.question(in: plan.learningLanguage, at: dayPart), questionLineLimit: nil,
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
                        ProgressStamp(date: summary.addedAt, source: summary.source)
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

/// When the summary was written and which model wrote it. The two stack when one row is too narrow for both.
private struct ProgressStamp: View {
    let date: Date
    let source: AnswerSource

    var body: some View {
        let dateText = Text(date, format: .dateTime.day().month(.abbreviated).year())
            .dsFont(.caption)
            .foregroundStyle(.ds(.muted))
        ViewThatFits(in: .horizontal) {
            HStack {
                dateText
                Spacer()
                SourceBadge(source: source)
            }
            VStack(alignment: .leading, spacing: DSMetrics.Spacing.xxs) {
                dateText
                SourceBadge(source: source)
            }
        }
    }
}

/// A full width card that opens one feature: an icon tile, a title, one line about it and an arrow.
/// At accessibility text sizes the tile and the arrow move above the text, so the text gets the card's full width.
struct FeatureCard: View {
    let icon: DSIcon
    let tileFill: DSColor
    let title: LocalizedStringResource
    let subtitle: LocalizedStringResource
    let action: () -> Void
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    var body: some View {
        Button(action: action) {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: DSMetrics.Spacing.sm) {
                    HStack(alignment: .top, spacing: DSMetrics.Spacing.sm) {
                        DSIconTile(icon, fill: tileFill)
                        Spacer(minLength: 0)
                        arrow
                    }
                    FeatureCardText(title: title, subtitle: subtitle)
                }
            } else {
                HStack(spacing: DSMetrics.Spacing.sm) {
                    DSIconTile(icon, fill: tileFill)
                    FeatureCardText(title: title, subtitle: subtitle)
                    Spacer(minLength: DSMetrics.Spacing.xs)
                    arrow
                }
            }
        }
        .buttonStyle(.card())
    }

    private var arrow: some View {
        DSIconView(.arrow, size: DSMetrics.Size.arrowIcon)
            .foregroundStyle(.ds(.text))
    }
}

private struct FeatureCardText: View {
    let title: LocalizedStringResource
    let subtitle: LocalizedStringResource

    var body: some View {
        VStack(alignment: .leading, spacing: DSMetrics.Spacing.xxs) {
            Text(title)
                .dsFont(.heading)
                .foregroundStyle(.ds(.text))
            Text(subtitle)
                .dsFont(.callout)
                .foregroundStyle(.ds(.muted))
        }
        .multilineTextAlignment(.leading)
    }
}
