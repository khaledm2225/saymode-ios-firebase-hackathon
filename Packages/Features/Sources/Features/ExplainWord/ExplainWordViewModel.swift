import Domain
import Foundation
import Observation

/// The state of the Explain a word screen.
@MainActor
@Observable
public final class ExplainWordViewModel {
    public enum Phase: Equatable {
        case writing
        case explaining
        case explained(WordExplanation)
        case failed(Failure)
    }

    public enum Failure: Equatable {
        case wordTooLong
        case couldNotExplain
    }

    public var word = ""
    public private(set) var phase: Phase = .writing
    /// True while the screen asks whether the text may go to the cloud model.
    public var isAskingForCloudPermission = false

    public let learningLanguage: Language
    private let ownLanguage: Language
    private let useCase: ExplainWordUseCase
    private let consent: any CloudConsent

    public init(useCase: ExplainWordUseCase, consent: any CloudConsent, learningLanguage: Language, ownLanguage: Language) {
        self.useCase = useCase
        self.consent = consent
        self.learningLanguage = learningLanguage
        self.ownLanguage = ownLanguage
    }

    public var canExplain: Bool {
        phase != .explaining && !word.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    public func explain() async {
        guard canExplain else { return }
        phase = .explaining
        do {
            let explanation = try await useCase.explain(word, learningLanguage: learningLanguage, ownLanguage: ownLanguage)
            phase = .explained(explanation)
        } catch AnswerError.cloudPermissionNeeded {
            phase = .writing
            isAskingForCloudPermission = true
        } catch ExplainWordError.wordTooLong {
            phase = .failed(.wordTooLong)
        } catch {
            phase = .failed(.couldNotExplain)
        }
    }

    /// The user said yes to the cloud. The choice is saved, and the same word is explained again.
    public func allowCloud() async {
        consent.allowCloud()
        isAskingForCloudPermission = false
        await explain()
    }

    public func declineCloud() {
        isAskingForCloudPermission = false
    }
}
