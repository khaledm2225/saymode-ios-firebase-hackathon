import AVFAudio
import XCTest
import Domain
@testable import SpeechKit

/// The speaker gets silent synthesizers here, so no sound plays.
/// The tests tell it themselves when an utterance started or ended, like the system does.
@MainActor
final class SystemVoiceSpeakerTests: XCTestCase {
    private let source = SilentSynthesizerSource()
    private lazy var speaker = SystemVoiceSpeaker(makeSynthesizer: source.makeSynthesizer)

    private let greeting = [
        SpokenPassage(text: "How is your morning going?", language: .english),
        SpokenPassage(text: "Muy bien, gracias", language: .spanish)
    ]
    private let question = [SpokenPassage(text: "¿Qué tal tu mañana?", language: .spanish)]

    func test_speak_queuesThePassagesInOrder() async {
        let reading = await startReading(greeting)

        XCTAssertEqual(source.synthesizers.count, 1)
        XCTAssertEqual(source.synthesizers[0].queuedUtterances.map(\.speechString), ["How is your morning going?", "Muy bien, gracias"])
        await stop(reading)
    }

    func test_speak_returns_whenTheLastUtteranceFinished() async {
        let reading = await startReading(greeting)
        let utterances = source.synthesizers[0].queuedUtterances

        speaker.utteranceEnded(utterances[0], wasCancelled: false)
        speaker.utteranceEnded(utterances[1], wasCancelled: false)

        await reading.value
    }

    func test_speak_keepsReading_whenAnUtteranceBeforeTheLastFinished() async {
        let reading = await startReading(greeting)
        let synthesizer = source.synthesizers[0]

        speaker.utteranceEnded(synthesizer.queuedUtterances[0], wasCancelled: false)

        XCTAssertEqual(synthesizer.stopCount, 0)
        await stop(reading)
    }

    func test_speak_returns_whenAnUtteranceWasCancelled() async {
        let reading = await startReading(greeting)

        speaker.utteranceEnded(source.synthesizers[0].queuedUtterances[0], wasCancelled: true)

        await reading.value
    }

    func test_stop_stopsTheSynthesizer_andTheReadingIsOver() async {
        let reading = await startReading(greeting)

        speaker.stop()
        await reading.value

        XCTAssertEqual(source.synthesizers[0].stopCount, 1)
    }

    func test_speak_readsWithANewSynthesizer_whenItReplacesAReading() async {
        let replacedReading = await startReading(greeting)

        let newReading = await startReading(question)
        await replacedReading.value

        XCTAssertEqual(source.synthesizers.count, 2)
        XCTAssertEqual(source.synthesizers[0].stopCount, 1)
        XCTAssertEqual(source.synthesizers[1].queuedUtterances.map(\.speechString), ["¿Qué tal tu mañana?"])
        XCTAssertEqual(source.synthesizers[1].stopCount, 0)
        await stop(newReading)
    }

    func test_lateEndOfAReplacedReading_doesNotEndTheNewOne() async {
        let replacedReading = await startReading(greeting)
        let newReading = await startReading(question)
        await replacedReading.value

        speaker.utteranceEnded(source.synthesizers[0].queuedUtterances[0], wasCancelled: true)

        XCTAssertEqual(source.synthesizers[1].stopCount, 0)
        await stop(newReading)
    }

    func test_utteranceOfAStoppedReading_isStoppedAgain_whenItStartsAnyway() async {
        let stoppedReading = await startReading(greeting)
        let stoppedSynthesizer = source.synthesizers[0]
        speaker.stop()
        await stoppedReading.value

        speaker.utteranceStarted(stoppedSynthesizer.queuedUtterances[0], on: stoppedSynthesizer)

        XCTAssertEqual(stoppedSynthesizer.stopCount, 2)
    }

    func test_utteranceOfTheCurrentReading_goesOn_whenItStarts() async {
        let reading = await startReading(greeting)
        let synthesizer = source.synthesizers[0]

        speaker.utteranceStarted(synthesizer.queuedUtterances[0], on: synthesizer)

        XCTAssertEqual(synthesizer.stopCount, 0)
        await stop(reading)
    }

    func test_speak_returnsAtOnce_whenThereIsNothingToRead() async {
        await speaker.speak([])

        XCTAssertEqual(source.synthesizers.count, 0)
    }

    /// Asks the speaker to read and returns once its synthesizer holds the passages. The reading goes on until it ends.
    private func startReading(_ passages: [SpokenPassage]) async -> Task<Void, Never> {
        let reading = Task { await speaker.speak(passages) }
        await source.waitUntilASynthesizerWasMade()
        return reading
    }

    private func stop(_ reading: Task<Void, Never>) async {
        speaker.stop()
        await reading.value
    }
}
