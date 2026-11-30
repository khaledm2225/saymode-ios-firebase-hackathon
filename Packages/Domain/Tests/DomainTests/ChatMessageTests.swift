import XCTest
import Domain

final class ChatMessageTests: XCTestCase {
    func test_init_hasNoTranslationAndNoPhraseToTry_unlessGiven() {
        let message = ChatMessage(author: .user, text: "Hola Jody")

        XCTAssertNil(message.translation)
        XCTAssertNil(message.phraseToTry)
    }

    func test_init_keepsTheTranslationAndThePhraseToTry() {
        let withTranslation = ChatMessage(author: .jody(.cloud), text: "¿Qué tal tu día?", translation: "How is your day?")
        let withPhrase = ChatMessage(author: .jody(.onDevice), text: "How is your day?", phraseToTry: "Muy bien, gracias")

        XCTAssertEqual(withTranslation.translation, "How is your day?")
        XCTAssertEqual(withPhrase.phraseToTry, "Muy bien, gracias")
    }
}
