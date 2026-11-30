import XCTest
import Domain

final class SpokenPassagesTests: XCTestCase {
    private let phraseLabel = SpokenPassage(text: "Say it in Spanish", language: .english)

    func test_beginnerMessage_isReadInTheOwnLanguage_thenTheLabel_thenThePhraseInTheLanguageBeingLearned() {
        let message = ChatMessage(author: .jody(.onDevice), text: "Wie war dein Morgen?", phraseToTry: "Muy bien, gracias")

        XCTAssertEqual(passages(of: message, for: .beginner), [
            SpokenPassage(text: "Wie war dein Morgen?", language: .german),
            phraseLabel,
            SpokenPassage(text: "Muy bien, gracias", language: .spanish)
        ])
    }

    func test_beginnerMessage_isStillReadInTheOwnLanguage_whenItCameWithoutAPhrase() {
        let message = ChatMessage(author: .jody(.cloud), text: "Wie war dein Morgen?")

        XCTAssertEqual(passages(of: message, for: .beginner), [SpokenPassage(text: "Wie war dein Morgen?", language: .german)])
    }

    func test_intermediateMessage_isReadInTheLanguageBeingLearned_thenTheTranslationInTheOwnLanguage() {
        let message = ChatMessage(author: .jody(.cloud), text: "¿Qué tal tu mañana?", translation: "Wie war dein Morgen?")

        XCTAssertEqual(passages(of: message, for: .intermediate), [
            SpokenPassage(text: "¿Qué tal tu mañana?", language: .spanish),
            SpokenPassage(text: "Wie war dein Morgen?", language: .german)
        ])
    }

    func test_advancedMessage_isReadInTheLanguageBeingLearnedOnly() {
        let message = ChatMessage(author: .jody(.onDevice), text: "¿Qué tal tu mañana?")

        XCTAssertEqual(passages(of: message, for: .advanced), [SpokenPassage(text: "¿Qué tal tu mañana?", language: .spanish)])
    }

    /// The learner speaks German and learns Spanish, and the label is English, so every passage shows whose voice reads it.
    private func passages(of message: ChatMessage, for level: Level) -> [SpokenPassage] {
        let plan = try! LearnerPlan(name: nil, learningLanguage: .spanish, ownLanguage: .german, level: level, goals: [.travel])
        return message.spokenPassages(for: plan, phraseLabel: phraseLabel)
    }
}
