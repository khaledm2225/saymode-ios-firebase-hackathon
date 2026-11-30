import AVFAudio
import Domain

/// Reads passages aloud with the iPhone's own voices. It asks for no permission and records nothing.
@MainActor
public final class SystemVoiceSpeaker: NSObject, MessageSpeaking {
    private let makeSynthesizer: @MainActor () -> AVSpeechSynthesizer
    private var reading: Reading?

    /// What is being read, the synthesizer that reads it, and who waits for its end.
    private struct Reading {
        let synthesizer: AVSpeechSynthesizer
        let utterances: [AVSpeechUtterance]
        let end: CheckedContinuation<Void, Never>
    }

    public override convenience init() {
        self.init(makeSynthesizer: AVSpeechSynthesizer.init)
    }

    /// - Parameter makeSynthesizer: Makes the synthesizer of one reading. Tests pass silent ones.
    init(makeSynthesizer: @escaping @MainActor () -> AVSpeechSynthesizer) {
        self.makeSynthesizer = makeSynthesizer
    }

    public func canSpeak(_ language: Language) -> Bool {
        AVSpeechSynthesisVoice(language: language.voiceLanguageTag) != nil
    }

    public func speak(_ passages: [SpokenPassage]) async {
        stop()
        let utterances = passages.map(AVSpeechUtterance.init(passage:))
        guard !utterances.isEmpty else { return }
        let synthesizer = makeReadingSynthesizer()
        await withCheckedContinuation { end in
            reading = Reading(synthesizer: synthesizer, utterances: utterances, end: end)
            // The synthesizer queues them and reads one after the other.
            for utterance in utterances {
                synthesizer.speak(utterance)
            }
        }
    }

    public func stop() {
        guard let reading else { return }
        self.reading = nil
        reading.synthesizer.stopSpeaking(at: .immediate)
        reading.end.resume()
    }

    /// Every reading gets a synthesizer of its own. A synthesizer whose utterance was cancelled
    /// before its sound began often stays silent for the next one, so none is used twice.
    private func makeReadingSynthesizer() -> AVSpeechSynthesizer {
        let synthesizer = makeSynthesizer()
        // The synthesizer gets an audio session of its own. The system starts and ends it by itself,
        // and it mixes with other audio and lowers it while Jody speaks. So the app has no audio session code.
        synthesizer.usesApplicationAudioSession = false
        synthesizer.delegate = self
        return synthesizer
    }

    /// A stop that comes right after the passages were queued can miss them, and the synthesizer reads them anyway.
    /// Such an utterance is no part of the current reading, so its synthesizer is stopped again here.
    func utteranceStarted(_ utterance: AVSpeechUtterance, on synthesizer: AVSpeechSynthesizer) {
        guard !isPartOfCurrentReading(utterance) else { return }
        synthesizer.stopSpeaking(at: .immediate)
    }

    /// The reading ends with its last utterance, or with the first one that is cancelled.
    func utteranceEnded(_ utterance: AVSpeechUtterance, wasCancelled: Bool) {
        // A late callback from a reading that was stopped is not part of the current one, so it never ends it.
        guard let reading, isPartOfCurrentReading(utterance) else { return }
        if wasCancelled || utterance === reading.utterances.last {
            stop()
        }
    }

    private func isPartOfCurrentReading(_ utterance: AVSpeechUtterance) -> Bool {
        reading?.utterances.contains { $0 === utterance } ?? false
    }
}

/// The synthesizer does not say which thread it calls its delegate on, so the news goes to the main actor.
extension SystemVoiceSpeaker: AVSpeechSynthesizerDelegate {
    public nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didStart utterance: AVSpeechUtterance) {
        // The main actor only looks at which utterance this is and stops this synthesizer, so sending them there is safe.
        nonisolated(unsafe) let synthesizer = synthesizer
        nonisolated(unsafe) let utterance = utterance
        Task { @MainActor in
            utteranceStarted(utterance, on: synthesizer)
        }
    }

    public nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        tellMainActorAboutEnd(of: utterance, wasCancelled: false)
    }

    public nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        tellMainActorAboutEnd(of: utterance, wasCancelled: true)
    }

    private nonisolated func tellMainActorAboutEnd(of utterance: AVSpeechUtterance, wasCancelled: Bool) {
        // The main actor only looks at which utterance this is, so sending it there is safe.
        nonisolated(unsafe) let utterance = utterance
        Task { @MainActor in
            utteranceEnded(utterance, wasCancelled: wasCancelled)
        }
    }
}

extension AVSpeechUtterance {
    /// The passage with the system's voice for its language: the enhanced voice when the iPhone has it, the default one otherwise.
    convenience init(passage: SpokenPassage) {
        self.init(string: passage.text)
        voice = AVSpeechSynthesisVoice(language: passage.language.voiceLanguageTag)
    }
}
