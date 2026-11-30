import AVFAudio

/// Stands in for the system's synthesizer and plays no sound: nothing it is given reaches the real one.
/// It records what it was asked to read and how often it was told to stop.
final class SilentSynthesizer: AVSpeechSynthesizer {
    private(set) var queuedUtterances: [AVSpeechUtterance] = []
    private(set) var stopCount = 0

    override func speak(_ utterance: AVSpeechUtterance) {
        queuedUtterances.append(utterance)
    }

    @discardableResult
    override func stopSpeaking(at boundary: AVSpeechBoundary) -> Bool {
        stopCount += 1
        return true
    }
}

/// Hands the speaker a new silent synthesizer each time it asks, and keeps them in the order they were made.
@MainActor
final class SilentSynthesizerSource {
    private(set) var synthesizers: [SilentSynthesizer] = []
    private let (madeSynthesizers, synthesizerMade) = AsyncStream.makeStream(of: Void.self)

    func makeSynthesizer() -> AVSpeechSynthesizer {
        let synthesizer = SilentSynthesizer()
        synthesizers.append(synthesizer)
        synthesizerMade.yield()
        return synthesizer
    }

    /// Returns once the speaker asked for a synthesizer. Each call waits for one more.
    func waitUntilASynthesizerWasMade() async {
        for await _ in madeSynthesizers { return }
    }
}
