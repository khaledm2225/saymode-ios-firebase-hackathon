import DesignSystem
import Domain
import SharedUI
import SwiftUI

/// Fix my sentence: the user writes a sentence, Jody shows the fix and explains the mistake.
public struct FixSentenceView: View {
    @State private var viewModel: FixSentenceViewModel
    @FocusState private var isWriting: Bool
    private let onBack: () -> Void

    public init(viewModel: FixSentenceViewModel, onBack: @escaping () -> Void) {
        _viewModel = State(initialValue: viewModel)
        self.onBack = onBack
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DSMetrics.Spacing.lg) {
                ScreenHeader(title: SharedText.fixSentenceTitle, onBack: onBack)
                JodySays(line: .catalog("fix.jody"))
                sentenceField
                Button {
                    isWriting = false
                    Task { await viewModel.fix() }
                } label: {
                    Text(.catalog("fix.button"))
                }
                .buttonStyle(.sticker(.primary))
                .disabled(!viewModel.canFix)
                answer
            }
            .padding(DSMetrics.Spacing.lg)
            .dsReadableWidth()
        }
        .scrollDismissesKeyboard(.interactively)
        .dsGround()
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $viewModel.isAskingForCloudPermission) {
            CloudPermissionSheet(
                onAllow: { Task { await viewModel.allowCloud() } },
                onDecline: { viewModel.declineCloud() }
            )
        }
    }

    private var sentenceField: some View {
        VStack(alignment: .leading, spacing: DSMetrics.Spacing.xs) {
            Text(fieldLabel)
                .dsFont(.caption)
                .foregroundStyle(.ds(.muted))
            TextField(text: $viewModel.sentence, axis: .vertical) {
                Text(.catalog("fix.field.placeholder"))
            }
            .lineLimit(2...6)
            .autocorrectionDisabled()
            .focused($isWriting)
            .dsInputField()
            .accessibilityLabel(Text(fieldLabel))
        }
    }

    private var fieldLabel: LocalizedStringResource {
        .catalog("fix.field.label \(String(localized: viewModel.learningLanguage.name))")
    }

    @ViewBuilder
    private var answer: some View {
        switch viewModel.phase {
        case .writing:
            EmptyView()
        case .fixing:
            TypingDots()
        case .fixed(let fix) where fix.foundMistake:
            FixCard(fix: fix)
        case .fixed(let fix):
            AlreadyRightCard(source: fix.source)
        case .failed(let failure):
            Text(failure.message)
                .dsFont(.bodyStrong)
                .foregroundStyle(.ds(.bubblegum))
        }
    }
}

/// "Jody fixed it": the right sentence, what the user wrote, and the reason in their own language.
struct FixCard: View {
    let fix: SentenceFix
    var body: some View {
        DSStaticCard(fill: .sunTint, line: .sun) {
            VStack(alignment: .leading, spacing: DSMetrics.Spacing.xs) {
                HStack(spacing: DSMetrics.Spacing.xxs) {
                    DSIconView(.fix, size: DSMetrics.Size.labelIcon, relativeTo: .caption)
                    Text(SharedText.fixCardLabel)
                }
                .dsFont(.label)
                .foregroundStyle(.ds(.sun))
                Text(verbatim: fix.correctedSentence)
                    .dsFont(.heading)
                    .foregroundStyle(.ds(.sun))
                Text("\(Text(SharedText.fixCardYouWrote).foregroundStyle(.ds(.muted))) \(Text(verbatim: fix.mistake).strikethrough(true, color: .ds(.bubblegum)))")
                    .dsFont(.bodyStrong)
                    .foregroundStyle(.ds(.text))
                Text(verbatim: fix.reason)
                    .dsFont(.callout)
                    .foregroundStyle(.ds(.text))
                SourceBadge(source: fix.source)
                    .padding(.top, DSMetrics.Spacing.xxs)
            }
        }
    }
}

/// Shown when the sentence had no mistake.
private struct AlreadyRightCard: View {
    let source: AnswerSource

    var body: some View {
        DSStaticCard {
            VStack(alignment: .leading, spacing: DSMetrics.Spacing.xs) {
                Text(.catalog("fix.right.title"))
                    .dsFont(.heading)
                    .foregroundStyle(.ds(.text))
                Text(.catalog("fix.right.body"))
                    .dsFont(.callout)
                    .foregroundStyle(.ds(.muted))
                SourceBadge(source: source)
                    .padding(.top, DSMetrics.Spacing.xxs)
            }
        }
    }
}

private extension FixSentenceViewModel.Failure {
    var message: LocalizedStringResource {
        switch self {
        case .sentenceTooLong: .catalog("fix.error.tooLong \(FixSentenceUseCase.maxSentenceLength)")
        case .couldNotFix: .catalog("fix.error.couldNotFix")
        }
    }
}
