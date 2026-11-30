import DesignSystem
import Domain
import SharedUI
import SwiftUI

/// Home: the greeting, one card per feature, and the user's progress.
public struct HomeView: View {
    private let plan: LearnerPlan
    /// Jody's latest message in the chat. Nil before the chat starts.
    private let latestJodyMessage: ChatMessage?
    private let progress: ProgressViewModel
    private let onOpenChat: () -> Void
    private let onOpen: (HomeRoute) -> Void
    @State private var dayPart = DayPart(date: .now)

    public init(plan: LearnerPlan, latestJodyMessage: ChatMessage?, progress: ProgressViewModel,
                onOpenChat: @escaping () -> Void, onOpen: @escaping (HomeRoute) -> Void) {
        self.plan = plan
        self.latestJodyMessage = latestJodyMessage
        self.progress = progress
        self.onOpenChat = onOpenChat
        self.onOpen = onOpen
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DSMetrics.Spacing.md) {
                header
                chatCard
                FeatureCard(
                    icon: .fix,
                    tileFill: .bubblegum,
                    title: SharedText.fixSentenceTitle,
                    subtitle: .catalog("home.fix.body")
                ) {
                    onOpen(.fixSentence)
                }
                FeatureCard(
                    icon: .word,
                    tileFill: .sun,
                    title: SharedText.explainWordTitle,
                    subtitle: .catalog("home.word.body")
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
            Text(.catalog("home.title"))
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
        if let message = latestJodyMessage, case .jody(let source) = message.author {
            ChatCard(question: message.text, questionLineLimit: ChatCard.replyPreviewLines,
                     subtitle: .catalog("home.chat.body.reply \(languageName)"),
                     source: source, action: onOpenChat)
        } else {
            ChatCard(question: ChatOpener.question(for: plan, at: dayPart), questionLineLimit: nil,
                     subtitle: dayPart.chatInvitation(in: languageName), source: nil, action: onOpenChat)
        }
    }

    private var progressSection: some View {
        VStack(alignment: .leading, spacing: DSMetrics.Spacing.sm) {
            Text(.catalog("home.progress.title"))
                .dsFont(.heading)
                .foregroundStyle(.ds(.text))
                .accessibilityAddTraits(.isHeader)
            DSStaticCard {
                VStack(alignment: .leading, spacing: DSMetrics.Spacing.xs) {
                    if progress.isWriting {
                        TypingDots()
                        Text(.catalog("home.progress.writing"))
                            .dsFont(.callout)
                            .foregroundStyle(.ds(.muted))
                    } else if let summary = progress.summary {
                        ProgressStamp(date: summary.addedAt, source: summary.source)
                        Text(verbatim: summary.text)
                            .dsFont(.calloutStrong)
                            .foregroundStyle(.ds(.text))
                    } else {
                        Text(.catalog("home.progress.empty"))
                            .dsFont(.callout)
                            .foregroundStyle(.ds(.muted))
                    }
                    if progress.didFailToSave {
                        FailureLine(text: .catalog("home.progress.error"))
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
