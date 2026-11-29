import DesignSystem
import Domain
import SwiftUI

/// Explain a word: the user writes a word, Jody shows its meaning, an example and how to say it.
public struct ExplainWordView: View {
    @State private var viewModel: ExplainWordViewModel
    @FocusState private var isWriting: Bool
    private let onBack: () -> Void

    public init(viewModel: ExplainWordViewModel, onBack: @escaping () -> Void) {
        _viewModel = State(initialValue: viewModel)
        self.onBack = onBack
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DSMetrics.Spacing.lg) {
                ScreenHeader(title: .features("word.title"), onBack: onBack)
                JodySays(line: .features("word.jody \(languageName)"))
                wordField
                Button {
                    isWriting = false
                    Task { await viewModel.explain() }
                } label: {
                    Text(.features("word.button"))
                }
                .buttonStyle(.sticker(.primary))
                .disabled(!viewModel.canExplain)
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

    private var languageName: String {
        String(localized: viewModel.learningLanguage.name)
    }

    private var wordField: some View {
        VStack(alignment: .leading, spacing: DSMetrics.Spacing.xs) {
            Text(.features("word.field.label \(languageName)"))
                .dsFont(.caption)
                .foregroundStyle(.ds(.muted))
            TextField(text: $viewModel.word) {
                Text(.features("word.field.placeholder"))
            }
            .autocorrectionDisabled()
            .textInputAutocapitalization(.never)
            .focused($isWriting)
            .dsInputField()
            .accessibilityLabel(Text(.features("word.field.label \(languageName)")))
        }
    }

    @ViewBuilder
    private var answer: some View {
        switch viewModel.phase {
        case .writing:
            EmptyView()
        case .explaining:
            TypingDots()
        case .explained(let explanation):
            WordCard(explanation: explanation)
        case .failed(.wordTooLong):
            FailureLine(text: .features("word.error.tooLong \(ExplainWordUseCase.maxWordLength)"))
        case .failed(.couldNotExplain):
            FailureLine(text: .features("word.error.couldNotExplain"))
        }
    }
}

/// The word, how to say it, what it means and one example.
private struct WordCard: View {
    let explanation: WordExplanation

    var body: some View {
        DSStaticCard {
            VStack(alignment: .leading, spacing: DSMetrics.Spacing.xs) {
                Text(verbatim: explanation.word)
                    .dsFont(.title)
                    .foregroundStyle(.ds(.text))
                if !explanation.pronunciation.isEmpty {
                    Text(verbatim: explanation.pronunciation)
                        .dsFont(.calloutStrong)
                        .foregroundStyle(.ds(.muted))
                }
                Text(verbatim: explanation.meaning)
                    .dsFont(.bodyStrong)
                    .foregroundStyle(.ds(.text))
                Text(verbatim: explanation.example)
                    .dsFont(.callout)
                    .foregroundStyle(.ds(.muted))
                SourceBadge(source: explanation.source)
                    .padding(.top, DSMetrics.Spacing.xxs)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

/// One line that says what went wrong.
struct FailureLine: View {
    let text: LocalizedStringResource

    var body: some View {
        Text(text)
            .dsFont(.bodyStrong)
            .foregroundStyle(.ds(.bubblegum))
    }
}
