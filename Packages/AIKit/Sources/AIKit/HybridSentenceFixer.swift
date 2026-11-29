import Foundation
import Domain
import FoundationModels

/// Picks who answers: the on-device model when it can, the cloud model when it can't.
public struct HybridSentenceFixer: SentenceFixing {
   
    let onDeviceEngine: any SentenceFixEngine
    let cloudEngine: any SentenceFixEngine
    let availability: any OnDeviceAvailability
    let consent: any CloudConsent

    public func fix(_ request: FixRequest) async throws -> SentenceFix {
        if availability.isAvailable(for: [request.learningLanguage, request.ownLanguage]) {
            do {
                return try await fix(request, using: onDeviceEngine, source: .onDevice)
            } catch is CancellationError {
                throw CancellationError()
            } catch {
                // The on-device model could not answer this one, so the cloud gets one try.
            }
        }

        guard consent.isCloudAllowed else { throw AnswerError.cloudPermissionNeeded }
        return try await fix(request, using: cloudEngine, source: .cloud)
    }

    /// The source is set here, never by a model, so the "who answered" badge cannot be wrong.
    private func fix(
        _ request: FixRequest,
        using engine: any SentenceFixEngine,
        source: AnswerSource
    ) async throws -> SentenceFix {
        let draft = try await engine.fix(request)
        guard !draft.correctedSentence.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw AnswerError.emptyAnswer
        }
        return SentenceFix(
            correctedSentence: draft.correctedSentence,
            mistake: draft.mistake,
            reason: draft.reason,
            source: source
        )
    }
}

extension HybridSentenceFixer {
    /// The fixer the app uses: Apple's on-device model first, then the cloud model it is given.
    /// The cloud model is asked for on every request, so the app can change it while running.
    public init<CloudModel: LanguageModel>(
        cloudModel: @escaping @Sendable () async throws -> CloudModel,
        consent: any CloudConsent
    ) {
        self.init(
            onDeviceEngine: ModelSentenceFixEngine { SystemLanguageModel.default },
            cloudEngine: ModelSentenceFixEngine(model: cloudModel),
            availability: AppleOnDeviceAvailability(),
            consent: consent
        )
    }
}
