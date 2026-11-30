import Domain
import Foundation
import Observation

/// The state of the Fix my sentence screen.
@MainActor
@Observable
public final class FixSentenceViewModel {
    public enum Phase: Equatable {
        case writing
        case fixing
        case fixed(SentenceFix)
        case failed(Failure)
    }

    public enum Failure: Equatable {
        case sentenceTooLong
        case couldNotFix
    }

    public var sentence = ""
    public private(set) var phase: Phase = .writing
    /// True while the screen asks whether the text may go to the cloud model.
    public var isAskingForCloudPermission = false

    public let learningLanguage: Language
    private let ownLanguage: Language
    private let useCase: FixSentenceUseCase
    private let consent: any CloudConsent

    public init(useCase: FixSentenceUseCase, consent: any CloudConsent, learningLanguage: Language, ownLanguage: Language) {
        self.useCase = useCase
        self.consent = consent
        self.learningLanguage = learningLanguage
        self.ownLanguage = ownLanguage
    }

    public var canFix: Bool {
        phase != .fixing && !sentence.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    public func fix() async {
        guard canFix else { return }
        phase = .fixing
        do {
            let fix = try await useCase.fix(sentence, learningLanguage: learningLanguage, ownLanguage: ownLanguage)
            phase = .fixed(fix)
        } catch AnswerError.cloudPermissionNeeded {
            phase = .writing
            isAskingForCloudPermission = true
        } catch FixSentenceError.sentenceTooLong {
            phase = .failed(.sentenceTooLong)
        } catch {
            phase = .failed(.couldNotFix)
        }
    }

    /// The user said yes to the cloud. The choice is saved, and the same sentence is fixed again.
    public func allowCloud() async {
        consent.allowCloud()
        isAskingForCloudPermission = false
        await fix()
    }

    public func declineCloud() {
        isAskingForCloudPermission = false
    }
}
