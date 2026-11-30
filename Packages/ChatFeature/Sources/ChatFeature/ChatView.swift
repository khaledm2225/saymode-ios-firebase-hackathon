import DesignSystem
import Domain
import SharedUI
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
            ChatTopBar(languageName: languageName, onClose: close)
            ScrollView {
                LazyVStack(alignment: .leading, spacing: DSMetrics.Spacing.sm) {
                    if let startedAt = viewModel.startedAt {
                        Text(.catalog("chat.today \(startedAt.formatted(date: .omitted, time: .shortened))"))
                            .dsFont(.caption)
                            .foregroundStyle(.ds(.muted))
                            .frame(maxWidth: .infinity)
                    }
                    ForEach(viewModel.entries) { entry in
                        ChatRow(entry: entry, languageName: languageName, viewModel: viewModel)
                    }
                    if viewModel.isJodyTyping {
                        TypingDots()
                    }
                    if viewModel.didFailToAnswer {
                        failure
                    }
                }
                .padding(DSMetrics.Spacing.md)
                .dsReadableWidth()
            }
            .defaultScrollAnchor(.top, for: .alignment)
            .defaultScrollAnchor(.bottom, for: .initialOffset)
            .defaultScrollAnchor(.bottom, for: .sizeChanges)
            .scrollDismissesKeyboard(.interactively)
            ChatComposer(viewModel: viewModel, languageName: languageName)
        }
        .dsGround()
        .task { await viewModel.open() }
        .onDisappear { viewModel.chatClosed() }
        .sheet(isPresented: $viewModel.isAskingForCloudPermission, onDismiss: { viewModel.cloudQuestionClosed() }) {
            CloudPermissionSheet(
                onAllow: { Task { await viewModel.allowCloud() } },
                onDecline: { viewModel.declineCloud() }
            )
        }
    }

    private var languageName: String {
        viewModel.learningLanguageName
    }

    /// The tap on Close stops Jody's voice at once. `onDisappear` is the safety net for any other way the page goes away.
    private func close() {
        viewModel.chatClosed()
        onClose()
    }

    private var failure: some View {
        VStack(alignment: .leading, spacing: DSMetrics.Spacing.xs) {
            FailureLine(text: .catalog("chat.error"))
            Button {
                Task { await viewModel.tryAgain() }
            } label: {
                Text(.catalog("chat.retry"))
            }
            .buttonStyle(.sticker(.secondary))
        }
    }
}

private extension DynamicTypeSize {
    /// The chat's bars and round buttons stop growing here, like the system's own bars, so the messages keep the screen.
    static let largestForChatControls = DynamicTypeSize.accessibility1
}

/// The bar above the messages: the Close button and who the user is talking to.
private struct ChatTopBar: View {
    let languageName: String
    let onClose: () -> Void

    var body: some View {
        HStack(spacing: DSMetrics.Spacing.sm) {
            DSRoundIconButton(.x, label: Text(.catalog("chat.close")), action: onClose)
            JodyHeader(subtitle: .catalog("chat.tutor \(languageName)"))
            Spacer(minLength: 0)
        }
        .padding(.horizontal, DSMetrics.Spacing.md)
        .padding(.vertical, DSMetrics.Spacing.sm)
        .dsReadableWidth()
        .dynamicTypeSize(...DynamicTypeSize.largestForChatControls)
    }
}

/// The bar under the messages: the draft field and the Send button.
private struct ChatComposer: View {
    @Bindable var viewModel: ChatViewModel
    let languageName: String
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// How many lines the draft may grow to before it scrolls inside the field.
    private static let draftLines = 1...4
    /// Fewer lines at accessibility text sizes, where each line is tall and the keyboard is open.
    private static let draftLinesAtAccessibilitySizes = 1...2

    var body: some View {
        VStack(alignment: .leading, spacing: DSMetrics.Spacing.xs) {
            if viewModel.isDraftTooLong {
                FailureLine(text: .catalog("chat.error.tooLong \(ChatWithJodyUseCase.maxMessageLength)"))
            }
            fieldAndSendLayout {
                TextField(text: $viewModel.draft, axis: .vertical) {
                    Text(.catalog("chat.field \(languageName)"))
                }
                .lineLimit(draftLineLimit)
                .autocorrectionDisabled()
                .dsInputField()
                DSRoundIconButton(.arrow, label: Text(.catalog("chat.send")), isProminent: true, iconRotation: .degrees(-90)) {
                    Task { await viewModel.send() }
                }
                .disabled(!viewModel.canSend)
                .padding(.bottom, DSMetrics.Spacing.xxs)
                .dynamicTypeSize(...DynamicTypeSize.largestForChatControls)
            }
        }
        .padding(DSMetrics.Spacing.md)
        .dsReadableWidth()
        .overlay(alignment: .top) {
            Rectangle()
                .fill(.ds(.edge))
                .frame(height: DSMetrics.Stroke.interactive)
        }
    }

    private var draftLineLimit: ClosedRange<Int> {
        dynamicTypeSize.isAccessibilitySize ? Self.draftLinesAtAccessibilitySizes : Self.draftLines
    }

    /// At accessibility text sizes Send sits under the field, so the draft keeps the full width.
    private var fieldAndSendLayout: AnyLayout {
        dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .trailing, spacing: DSMetrics.Spacing.xs))
            : AnyLayout(HStackLayout(alignment: .bottom, spacing: DSMetrics.Spacing.sm))
    }
}

/// Jody's face, her name and one line under it.
private struct JodyHeader: View {
    let subtitle: LocalizedStringResource
    @ScaledMetric(relativeTo: .body) private var faceSize = 44
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        HStack(spacing: DSMetrics.Spacing.sm) {
            // The face is decoration. At accessibility text sizes its width goes to the name.
            if !dynamicTypeSize.isAccessibilitySize {
                JodyFace(size: faceSize)
            }
            VStack(alignment: .leading, spacing: 0) {
                Text(.catalog("chat.name"))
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
    /// The name of the language being learned.
    let languageName: String
    let viewModel: ChatViewModel

    var body: some View {
        switch entry {
        case .message(let message):
            switch message.author {
            case .user:
                Bubble(fill: .popBlue) {
                    BubbleText(message.text)
                }
                .padding(.leading, DSMetrics.Spacing.xl)
                .frame(maxWidth: .infinity, alignment: .trailing)
            case .jody(let source):
                JodyRow(message: message, source: source, languageName: languageName, viewModel: viewModel)
                    .padding(.trailing, DSMetrics.Spacing.xl)
            }
        case .fix(_, let fix):
            ChatFixCard(fix: fix)
                .padding(.leading, DSMetrics.Spacing.xl)
        }
    }
}

/// One of Jody's messages: her bubble, with the speaker and the "who answered" badge under it.
private struct JodyRow: View {
    let message: ChatMessage
    let source: AnswerSource
    let languageName: String
    let viewModel: ChatViewModel
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let showsSpeaker = viewModel.canReadAloud(message)
        // The round speaker button needs more room under the bubble than the badge alone.
        VStack(alignment: .leading, spacing: showsSpeaker ? DSMetrics.Spacing.xs : DSMetrics.Spacing.xxs) {
            Bubble(fill: .bubble) {
                JodyBubbleText(message: message, languageName: languageName)
            }
            speakerAndBadgeLayout {
                if showsSpeaker {
                    ReadAloudButton(message: message, viewModel: viewModel)
                }
                SourceBadge(source: source)
            }
        }
    }

    /// At accessibility text sizes the badge sits under the speaker, so its words keep the full width.
    private var speakerAndBadgeLayout: AnyLayout {
        dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: DSMetrics.Spacing.xxs))
            : AnyLayout(HStackLayout(spacing: DSMetrics.Spacing.xs))
    }
}

/// The speaker under one of Jody's messages. A tap reads the whole message aloud.
/// While it reads, the button turns into a filled Stop button.
private struct ReadAloudButton: View {
    let message: ChatMessage
    let viewModel: ChatViewModel

    var body: some View {
        let isReading = viewModel.speakingMessageID == message.id
        DSRoundIconButton(isReading ? .x : .speaker,
                          label: Text(isReading ? .catalog("chat.readAloud.stop") : .catalog("chat.readAloud")),
                          isProminent: isReading) {
            Task { await viewModel.toggleReading(of: message) }
        }
        .dynamicTypeSize(...DynamicTypeSize.largestForChatControls)
    }
}

/// A message bubble: an accent or white fill with ink text and an ink outline.
private struct Bubble<Content: View>: View {
    let fill: DSColor
    @ViewBuilder let content: Content
    @ScaledMetric(relativeTo: .body) private var horizontalPadding = DSMetrics.Spacing.md
    @ScaledMetric(relativeTo: .body) private var verticalPadding = DSMetrics.Spacing.sm

    var body: some View {
        content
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

/// What someone wrote, as a bubble shows it.
private struct BubbleText: View {
    let text: String

    init(_ text: String) {
        self.text = text
    }

    var body: some View {
        Text(verbatim: text)
            .dsFont(.bodyStrong)
    }
}

/// Jody's message and the help that comes with it at the learner's level:
/// a phrase to answer with for a beginner, the translation for an intermediate learner.
private struct JodyBubbleText: View {
    let message: ChatMessage
    let languageName: String

    var body: some View {
        VStack(alignment: .leading, spacing: DSMetrics.Spacing.xs) {
            BubbleText(message.text)
            if let phrase = message.phraseToTry {
                VStack(alignment: .leading, spacing: DSMetrics.Spacing.xxs) {
                    Text(.phraseLabel(languageName: languageName))
                        .dsFont(.caption)
                    BubbleText(phrase)
                }
                .accessibilityElement(children: .combine)
            }
            if let translation = message.translation {
                Text(verbatim: translation)
                    .dsFont(.callout)
            }
        }
    }
}

/// "Jody fixed it" inside the chat: what the user wrote, the better words and the reason.
private struct ChatFixCard: View {
    let fix: MistakeFix
    var body: some View {
        DSStaticCard(fill: .sunTint, line: .sun) {
            VStack(alignment: .leading, spacing: DSMetrics.Spacing.xs) {
                HStack(spacing: DSMetrics.Spacing.xxs) {
                    DSIconView(.fix, size: DSMetrics.Size.labelIcon, relativeTo: .caption)
                    Text(SharedText.fixCardLabel)
                }
                .dsFont(.label)
                .foregroundStyle(.ds(.sun))
                Text("\(Text(SharedText.fixCardYouWrote).foregroundStyle(.ds(.muted))) \(Text(verbatim: fix.wrote).strikethrough(true, color: .ds(.bubblegum)))")
                    .dsFont(.calloutStrong)
                    .foregroundStyle(.ds(.text))
                Text("\(Text(.catalog("chat.fix.better")).foregroundStyle(.ds(.muted))) \(Text(verbatim: fix.better).foregroundStyle(.ds(.sun)))")
                    .dsFont(.calloutStrong)
                if !fix.reason.isEmpty {
                    Text(verbatim: fix.reason)
                        .dsFont(.callout)
                        .foregroundStyle(.ds(.text))
                }
                SourceBadge(source: fix.source)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
