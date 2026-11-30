import AVFAudio
import XCTest
import Domain
@testable import SpeechKit

/// These tests only build utterances. Nothing is handed to a synthesizer, so no sound plays.
final class PassageUtteranceTests: XCTestCase {
    func test_utterance_saysThePassagesText() {
        let utterance = AVSpeechUtterance(passage: SpokenPassage(text: "Muy bien, gracias", language: .spanish))

        XCTAssertEqual(utterance.speechString, "Muy bien, gracias")
    }

    func test_utterance_usesTheSystemsVoiceForThePassagesLanguage() {
        let utterance = AVSpeechUtterance(passage: SpokenPassage(text: "Guten Morgen", language: .german))

        XCTAssertEqual(utterance.voice?.language, "de-DE")
    }
}
