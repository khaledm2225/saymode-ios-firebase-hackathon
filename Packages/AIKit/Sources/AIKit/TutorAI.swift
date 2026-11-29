import Domain
import FoundationModels

/// Everything Jody can do with a model. The app creates one and hands its parts to the screens.
/// Apple's on-device model answers first, and the cloud model it is given answers when that one can't.
public struct TutorAI: Sendable {
    /// How long the on-device model may take before the cloud is asked instead.
    static let onDeviceTimeLimit: Duration = .seconds(30)
    /// Every answer in saymode is a few short sentences, so a longer one means the on-device model ran away.
    static let onDeviceMaxAnswerTokens = 400

    private let generator: HybridGenerator

    /// - Parameter cloudModel: Asked for on every cloud request, so the app can change the model while running.
    public init<CloudModel: LanguageModel>(
        cloudModel: @escaping @Sendable () async throws -> CloudModel,
        consent: any CloudConsent
    ) {
        generator = HybridGenerator(
            onDeviceEngine: TimeLimitedEngine(
                engine: ModelGenerationEngine(model: { SystemLanguageModel.default }, maxAnswerTokens: Self.onDeviceMaxAnswerTokens),
                limit: Self.onDeviceTimeLimit
            ),
            cloudEngine: RetryingEngine(engine: ModelGenerationEngine(model: cloudModel)),
            availability: AppleOnDeviceAvailability(),
            consent: consent
        )
    }

    public var sentenceFixer: any SentenceFixing {
        HybridSentenceFixer(generator: generator)
    }

    public var wordExplainer: any WordExplaining {
        HybridWordExplainer(generator: generator)
    }

    public var chatReplier: any ChatReplying {
        HybridChatReplier(generator: generator)
    }

    public var progressSummarizer: any ProgressSummarizing {
        HybridProgressSummarizer(generator: generator)
    }
}
