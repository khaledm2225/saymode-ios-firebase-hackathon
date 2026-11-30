import DesignSystem
import Domain
import SharedUI
import SwiftUI

/// Onboarding: the Welcome screen, then 5 numbered steps. The coordinator owns the path.
public struct OnboardingView: View {
    @State private var coordinator: OnboardingCoordinator

    public init(coordinator: OnboardingCoordinator) {
        _coordinator = State(initialValue: coordinator)
    }

    public var body: some View {
        NavigationStack(path: $coordinator.path) {
            WelcomeScreen(onStart: coordinator.start)
                .navigationDestination(for: OnboardingStep.self) { step in
                    screen(for: step)
                }
        }
    }

    @ViewBuilder
    private func screen(for step: OnboardingStep) -> some View {
        let viewModel = coordinator.viewModel
        switch step {
        case .name: NameStep(viewModel: viewModel, coordinator: coordinator)
        case .learningLanguage: LearningLanguageStep(viewModel: viewModel, coordinator: coordinator)
        case .ownLanguage: OwnLanguageStep(viewModel: viewModel, coordinator: coordinator)
        case .level: LevelStep(viewModel: viewModel, coordinator: coordinator)
        case .goals: GoalsStep(viewModel: viewModel, coordinator: coordinator)
        }
    }
}

private struct WelcomeScreen: View {
    let onStart: () -> Void
    @ScaledMetric(relativeTo: .body) private var faceSize = 40

    var body: some View {
        // On a normal text size the whole screen fits, so nothing scrolls.
        // With very large text the words need more room than the screen has, and the screen scrolls.
        ViewThatFits(in: .vertical) {
            fittedLayout
            scrollingLayout
        }
    }

    /// The art takes the room the words leave, so the screen never needs to scroll.
    private var fittedLayout: some View {
        VStack(alignment: .leading, spacing: DSMetrics.Spacing.md) {
            header
            WelcomeHero()
                .frame(minHeight: DSMetrics.Layout.heroMinHeight, idealHeight: DSMetrics.Layout.heroMinHeight,
                       maxHeight: .infinity)
            words
            startButton
                .padding(.top, DSMetrics.Spacing.xs)
        }
        .padding(DSMetrics.Spacing.lg)
        .dsReadableWidth()
        .dsGround()
        .toolbar(.hidden, for: .navigationBar)
    }

    private var scrollingLayout: some View {
        FillingScrollView {
            VStack(alignment: .leading, spacing: DSMetrics.Spacing.md) {
                header
                WelcomeHero()
                words
            }
        } footer: {
            startButton
        }
    }

    private var header: some View {
        HStack(spacing: DSMetrics.Spacing.xs) {
            JodyFace(size: faceSize)
            Text(.catalog("onboarding.welcome.header"))
                .dsFont(.heading)
                .foregroundStyle(.ds(.text))
        }
    }

    @ViewBuilder
    private var words: some View {
        Text(.catalog("onboarding.welcome.title"))
            .dsFont(.display)
            .foregroundStyle(.ds(.text))
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
        Text(.catalog("onboarding.welcome.body"))
            .dsFont(.callout)
            .foregroundStyle(.ds(.muted))
            .fixedSize(horizontal: false, vertical: true)
    }

    private var startButton: some View {
        Button(action: onStart) {
            ArrowLabel(text: .catalog("onboarding.welcome.start"))
        }
        .buttonStyle(.sticker(.primary))
    }
}

/// The hero art on its sun circle, with a greeting in each speech bubble: one for each language the app teaches.
/// The greetings are part of the picture, so they scale with it and not with the text size.
private struct WelcomeHero: View {
    private struct Greeting {
        let text: String
        /// The bubble's center, as a share of the art's width and height.
        let center: UnitPoint
    }

    private static let designWidth: CGFloat = 340
    @Environment(\.visibleScrollHeight) private var visibleScrollHeight
    private static let greetings = [
        Greeting(text: "Hola", center: UnitPoint(x: 0.188, y: 0.134)),
        Greeting(text: "Hello", center: UnitPoint(x: 0.562, y: 0.092)),
        Greeting(text: "Bonjour", center: UnitPoint(x: 0.826, y: 0.229)),
        Greeting(text: "Hallo", center: UnitPoint(x: 0.103, y: 0.352))
    ]

    /// The art keeps its shape, so a limit on its height is a limit on its width.
    private var widthLimit: CGFloat {
        visibleScrollHeight * DSMetrics.Layout.heroHeightShare * DSMetrics.Layout.heroAspect
    }

    var body: some View {
        DSCharacterView(.welcomeHero)
            .background {
                GeometryReader { proxy in
                    Circle()
                        .fill(.ds(.sun))
                        .frame(width: proxy.size.width * 0.744)
                        .position(x: proxy.size.width * 0.5, y: proxy.size.height * 0.59)
                }
            }
            .overlay {
                GeometryReader { proxy in
                    ForEach(Self.greetings, id: \.text) { greeting in
                        Text(verbatim: greeting.text)
                            .dsFont(.calloutStrong)
                            .dynamicTypeSize(.large)
                            .foregroundStyle(.ds(.ink))
                            .fixedSize()
                            .scaleEffect(proxy.size.width / Self.designWidth)
                            .position(x: proxy.size.width * greeting.center.x, y: proxy.size.height * greeting.center.y)
                    }
                }
                .accessibilityHidden(true)
            }
            // The sun circle and the greetings are attached above, so they follow the fitted art.
            .frame(maxWidth: widthLimit)
            .frame(maxWidth: .infinity)
    }
}

private struct NameStep: View {
    @Bindable var viewModel: OnboardingViewModel
    let coordinator: OnboardingCoordinator
    @ScaledMetric(relativeTo: .body) private var artHeight = 190

    var body: some View {
        OnboardingStepScreen(
            step: .name,
            jodyLine: .catalog("onboarding.name.jody"),
            title: .catalog("onboarding.name.title"),
            subtitle: .catalog("onboarding.name.body"),
            viewModel: viewModel,
            coordinator: coordinator
        ) {
            TextField(text: $viewModel.name) {
                Text(.catalog("onboarding.name.placeholder"))
            }
            .textContentType(.givenName)
            .autocorrectionDisabled()
            .submitLabel(.continue)
            .onSubmit {
                guard viewModel.canContinue(from: .name) else { return }
                Task { await coordinator.advance(from: .name) }
            }
            .dsInputField()
            DSCharacterView(.hey)
                .frame(height: artHeight)
                .frame(maxWidth: .infinity)
        } extraButton: {
            Button {
                Task { await coordinator.skipName() }
            } label: {
                Text(.catalog("onboarding.skip"))
            }
            .buttonStyle(.sticker(.secondary))
        }
    }
}

private struct LearningLanguageStep: View {
    let viewModel: OnboardingViewModel
    let coordinator: OnboardingCoordinator

    var body: some View {
        OnboardingStepScreen(
            step: .learningLanguage,
            title: .catalog("onboarding.learn.title"),
            subtitle: .catalog("onboarding.learn.body"),
            viewModel: viewModel,
            coordinator: coordinator
        ) {
            ForEach(Language.allCases, id: \.self) { language in
                SelectableCard(
                    title: Text(verbatim: language.nativeName),
                    subtitle: Text(language.name),
                    state: viewModel.learningLanguage == language ? .selected : .unselected
                ) {
                    viewModel.pickLearningLanguage(language)
                }
            }
        }
    }
}

private struct OwnLanguageStep: View {
    let viewModel: OnboardingViewModel
    let coordinator: OnboardingCoordinator

    var body: some View {
        OnboardingStepScreen(
            step: .ownLanguage,
            jodyLine: .catalog("onboarding.own.jody"),
            title: .catalog("onboarding.own.title"),
            viewModel: viewModel,
            coordinator: coordinator
        ) {
            ForEach(Language.allCases, id: \.self) { language in
                let isBeingLearned = viewModel.learningLanguage == language
                SelectableCard(
                    title: Text(verbatim: language.nativeName),
                    subtitle: Text(isBeingLearned ? .catalog("onboarding.own.learning") : language.name),
                    state: isBeingLearned ? .unavailable : viewModel.ownLanguage == language ? .selected : .unselected
                ) {
                    viewModel.ownLanguage = language
                }
            }
        }
    }
}

private struct LevelStep: View {
    let viewModel: OnboardingViewModel
    let coordinator: OnboardingCoordinator

    var body: some View {
        OnboardingStepScreen(
            step: .level,
            title: .catalog("onboarding.level.title \(learningLanguageName(viewModel))"),
            viewModel: viewModel,
            coordinator: coordinator
        ) {
            ForEach(Level.allCases, id: \.self) { level in
                SelectableCard(
                    title: Text(level.title),
                    subtitle: Text(level.subtitle),
                    state: viewModel.level == level ? .selected : .unselected
                ) {
                    viewModel.level = level
                }
            }
            JodySays(line: .catalog("onboarding.level.jody"))
        }
    }
}

private struct GoalsStep: View {
    let viewModel: OnboardingViewModel
    let coordinator: OnboardingCoordinator
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        OnboardingStepScreen(
            step: .goals,
            title: .catalog("onboarding.goal.title \(learningLanguageName(viewModel))"),
            subtitle: .catalog("onboarding.goal.body"),
            viewModel: viewModel,
            coordinator: coordinator
        ) {
            LazyVGrid(
                columns: AdaptiveColumns.gridItems(preferred: 2, for: dynamicTypeSize, spacing: DSMetrics.Spacing.md),
                spacing: DSMetrics.Spacing.md
            ) {
                ForEach(Goal.allCases, id: \.self) { goal in
                    SelectableCard(
                        title: Text(goal.title),
                        subtitle: Text(goal.subtitle),
                        state: viewModel.goals.contains(goal) ? .selected : .unselected,
                        layout: .tile
                    ) {
                        viewModel.toggle(goal)
                    } leading: {
                        DSIconTile(goal.icon, fill: goal.tileFill, castsShadow: true)
                    }
                }
            }
            if !viewModel.goals.isEmpty {
                JodySays(line: .catalog("onboarding.goal.jody"))
            }
            if viewModel.didFailToSave {
                Text(.catalog("onboarding.error.save"))
                    .dsFont(.bodyStrong)
                    .foregroundStyle(.ds(.bubblegum))
            }
        }
    }
}

@MainActor
private func learningLanguageName(_ viewModel: OnboardingViewModel) -> String {
    viewModel.learningLanguage.map { String(localized: $0.name) } ?? ""
}

/// The shared frame of a numbered step: back button, progress bar, title, the step's content and Continue.
private struct OnboardingStepScreen<Content: View, ExtraButton: View>: View {
    let step: OnboardingStep
    var jodyLine: LocalizedStringResource?
    let title: LocalizedStringResource
    var subtitle: LocalizedStringResource?
    let viewModel: OnboardingViewModel
    let coordinator: OnboardingCoordinator
    @ViewBuilder let content: Content
    @ViewBuilder let extraButton: ExtraButton

    var body: some View {
        FillingScrollView {
            VStack(alignment: .leading, spacing: DSMetrics.Spacing.md) {
                OnboardingStepHeader(step: step, onBack: coordinator.goBack)
                if let jodyLine {
                    JodySays(line: jodyLine)
                }
                Text(title)
                    .dsFont(.title)
                    .foregroundStyle(.ds(.text))
                    .accessibilityAddTraits(.isHeader)
                if let subtitle {
                    Text(subtitle)
                        .dsFont(.callout)
                        .foregroundStyle(.ds(.muted))
                }
                content
            }
        } footer: {
            Button {
                Task { await coordinator.advance(from: step) }
            } label: {
                ArrowLabel(text: .catalog("onboarding.continue"))
            }
            .buttonStyle(.sticker(.primary))
            .disabled(!viewModel.canContinue(from: step))
            extraButton
        }
    }
}

/// The back button and the progress bar. At accessibility text sizes the bar takes its own row,
/// so the large back button does not squeeze its segments.
private struct OnboardingStepHeader: View {
    let step: OnboardingStep
    let onBack: () -> Void
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: DSMetrics.Spacing.sm))
            : AnyLayout(HStackLayout(spacing: DSMetrics.Spacing.sm))
        layout {
            DSBackButton(action: onBack)
            SegmentedProgressBar(current: step.rawValue, total: OnboardingStep.allCases.count)
        }
    }
}

extension OnboardingStepScreen where ExtraButton == EmptyView {
    init(step: OnboardingStep, jodyLine: LocalizedStringResource? = nil, title: LocalizedStringResource,
         subtitle: LocalizedStringResource? = nil, viewModel: OnboardingViewModel, coordinator: OnboardingCoordinator,
         @ViewBuilder content: () -> Content) {
        self.init(step: step, jodyLine: jodyLine, title: title, subtitle: subtitle, viewModel: viewModel,
                  coordinator: coordinator, content: content, extraButton: { EmptyView() })
    }
}

private extension Language {
    /// The language's name in that language. It is the same in every app language, so it is not translated.
    var nativeName: String {
        switch self {
        case .english: "English"
        case .spanish: "Español"
        case .french: "Français"
        case .german: "Deutsch"
        }
    }
}

private extension Level {
    var title: LocalizedStringResource {
        switch self {
        case .beginner: .catalog("level.beginner")
        case .intermediate: .catalog("level.intermediate")
        case .advanced: .catalog("level.advanced")
        }
    }

    var subtitle: LocalizedStringResource {
        switch self {
        case .beginner: .catalog("level.beginner.detail")
        case .intermediate: .catalog("level.intermediate.detail")
        case .advanced: .catalog("level.advanced.detail")
        }
    }
}

private extension Goal {
    var title: LocalizedStringResource {
        switch self {
        case .work: .catalog("goal.work")
        case .travel: .catalog("goal.travel")
        case .interviews: .catalog("goal.interviews")
        case .everydayTalk: .catalog("goal.everydayTalk")
        }
    }

    var subtitle: LocalizedStringResource {
        switch self {
        case .work: .catalog("goal.work.detail")
        case .travel: .catalog("goal.travel.detail")
        case .interviews: .catalog("goal.interviews.detail")
        case .everydayTalk: .catalog("goal.everydayTalk.detail")
        }
    }

    var icon: DSIcon {
        switch self {
        case .work: .work
        case .travel: .travel
        case .interviews: .interview
        case .everydayTalk: .everyday
        }
    }

    var tileFill: DSColor {
        switch self {
        case .work: .bubblegum
        case .interviews: .sun
        case .travel, .everydayTalk: .popBlue
        }
    }
}
