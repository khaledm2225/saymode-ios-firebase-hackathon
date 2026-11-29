import DesignSystem
import Domain
import SwiftUI

/// The chat page: Jody's messages on the leading side, the user's on the trailing side, and the composer.
/// It opens full screen over the tab bar and closes with the Close button.
public struct ChatView: View {
    @State private var viewModel: ChatViewModel
    private let onClose: () -> Void

    public init(viewModel: ChatViewModel, onClose: @escaping () -> Void) {
        _viewModel = State(initialValue: viewModel)
        self.onClose = onClose
    }

    public var body: some View {
        VStack(spacing: 0) {
            topBar
            ScrollView {
                LazyVStack(alignment: .leading, spacing: DSMetrics.Spacing.sm) {
                    if let startedAt = viewModel.startedAt {
                        Text(.features("chat.today \(startedAt.formatted(date: .omitted, time: .shortened))"))
                            .dsFont(.caption)
                            .foregroundStyle(.ds(.muted))
                            .frame(maxWidth: .infinity)
                    }
                    ForEach(viewModel.entries) { entry in
                        ChatRow(entry: entry)
                    }
                    if viewModel.isJodyTyping {
                        TypingDots()
                    }
                    if viewModel.didFailToAnswer {
                        failure
                    }
                }
                .padding(DSMetrics.Spacing.md)
            }
            .defaultScrollAnchor(.top, for: .alignment)
            .defaultScrollAnchor(.bottom, for: .initialOffset)
            .defaultScrollAnchor(.bottom, for: .sizeChanges)
            .scrollDismissesKeyboard(.interactively)
            composer
        }
        .dsGround()
        .task { await viewModel.open() }
        .sheet(isPresented: $viewModel.isAskingForCloudPermission) {
            CloudPermissionSheet(
                onAllow: { Task { await viewModel.allowCloud() } },
                onDecline: { viewModel.declineCloud() }
            )
        }
    }

    private var languageName: String {
        String(localized: viewModel.plan.learningLanguage.name)
    }

    private var topBar: some View {
        HStack(spacing: DSMetrics.Spacing.sm) {
            DSRoundIconButton(.x, label: Text(.features("chat.close")), action: onClose)
            JodyHeader(subtitle: .features("chat.tutor \(languageName)"))
            Spacer(minLength: 0)
        }
        .padding(.horizontal, DSMetrics.Spacing.md)
        .padding(.vertical, DSMetrics.Spacing.sm)
    }

    private var failure: some View {
        VStack(alignment: .leading, spacing: DSMetrics.Spacing.xs) {
            FailureLine(text: .features("chat.error"))
            Button {
                Task { await viewModel.tryAgain() }
            } label: {
                Text(.features("chat.retry"))
            }
            .buttonStyle(.sticker(.secondary))
        }
    }

    private var composer: some View {
        VStack(alignment: .leading, spacing: DSMetrics.Spacing.xs) {
            if viewModel.isDraftTooLong {
                FailureLine(text: .features("chat.error.tooLong \(ChatWithJodyUseCase.maxMessageLength)"))
            }
            HStack(alignment: .bottom, spacing: DSMetrics.Spacing.sm) {
                TextField(text: $viewModel.draft, axis: .vertical) {
                    Text(.features("chat.field \(languageName)"))
                }
                .lineLimit(1...4)
                .autocorrectionDisabled()
                .dsInputField()
                DSRoundIconButton(.arrow, label: Text(.features("chat.send")), isProminent: true, iconRotation: .degrees(-90)) {
                    Task { await viewModel.send() }
                }
                .disabled(!viewModel.canSend)
                .padding(.bottom, DSMetrics.Spacing.xxs)
            }
        }
        .padding(DSMetrics.Spacing.md)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(.ds(.edge))
                .frame(height: DSMetrics.Stroke.interactive)
        }
    }
}

/// Jody's face, her name and one line under it.
private struct JodyHeader: View {
    let subtitle: LocalizedStringResource
    @ScaledMetric(relativeTo: .body) private var faceSize = 44

    var body: some View {
        HStack(spacing: DSMetrics.Spacing.sm) {
            JodyFace(size: faceSize)
            VStack(alignment: .leading, spacing: 0) {
                Text(.features("chat.name"))
                    .dsFont(.heading)
                    .foregroundStyle(.ds(.text))
                Text(subtitle)
                    .dsFont(.caption)
                    .foregroundStyle(.ds(.muted))
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}

private struct ChatRow: View {
    let entry: ChatEntry

    var body: some View {
        switch entry {
        case .message(let message):
            switch message.author {
            case .user:
                Bubble(text: message.text, fill: .popBlue)
                    .padding(.leading, DSMetrics.Spacing.xl)
                    .frame(maxWidth: .infinity, alignment: .trailing)
            case .jody(let source):
                VStack(alignment: .leading, spacing: DSMetrics.Spacing.xxs) {
                    Bubble(text: message.text, fill: .bubble)
                    SourceBadge(source: source)
                }
                .padding(.trailing, DSMetrics.Spacing.xl)
            }
        case .fix(_, let fix):
            ChatFixCard(fix: fix)
                .padding(.leading, DSMetrics.Spacing.xl)
        }
    }
}

/// A message bubble: an accent or white fill with ink text and an ink outline.
private struct Bubble: View {
    let text: String
    let fill: DSColor
    @ScaledMetric(relativeTo: .body) private var horizontalPadding = DSMetrics.Spacing.md
    @ScaledMetric(relativeTo: .body) private var verticalPadding = DSMetrics.Spacing.sm

    var body: some View {
        Text(verbatim: text)
            .dsFont(.bodyStrong)
            .foregroundStyle(.ds(.ink))
            .padding(.horizontal, horizontalPadding)
            .padding(.vertical, verticalPadding)
            .background(.ds(fill), in: RoundedRectangle(cornerRadius: DSMetrics.Radius.option))
            .overlay {
                RoundedRectangle(cornerRadius: DSMetrics.Radius.option)
                    .strokeBorder(.ds(.ink), lineWidth: DSMetrics.Stroke.interactive)
            }
    }
}

/// "Jody fixed it" inside the chat: what the user wrote, the better words and the reason.
private struct ChatFixCard: View {
    let fix: MistakeFix
    @ScaledMetric(relativeTo: .caption) private var iconSize = 15

    var body: some View {
        DSStaticCard(fill: .sunTint, line: .sun) {
            VStack(alignment: .leading, spacing: DSMetrics.Spacing.xs) {
                HStack(spacing: DSMetrics.Spacing.xxs) {
                    DSIconView(.fix, size: iconSize, relativeTo: .caption)
                    Text(.features("fix.card.label"))
                }
                .dsFont(.label)
                .foregroundStyle(.ds(.sun))
                Text("\(Text(.features("fix.card.youWrote")).foregroundStyle(.ds(.muted))) \(Text(verbatim: fix.wrote).strikethrough(true, color: .ds(.bubblegum)))")
                    .dsFont(.calloutStrong)
                    .foregroundStyle(.ds(.text))
                Text("\(Text(.features("chat.fix.better")).foregroundStyle(.ds(.muted))) \(Text(verbatim: fix.better).foregroundStyle(.ds(.sun)))")
                    .dsFont(.calloutStrong)
                if !fix.reason.isEmpty {
                    Text(verbatim: fix.reason)
                        .dsFont(.callout)
                        .foregroundStyle(.ds(.text))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
