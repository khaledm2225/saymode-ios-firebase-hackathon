import XCTest
import Domain

final class SentenceFixTests: XCTestCase {
    func test_foundMistake_isTrue_whenTheModelNamedAMistake() {
        XCTAssertTrue(SentenceFix.sample.foundMistake)
    }

    func test_foundMistake_isFalse_whenTheMistakeIsEmpty() {
        let fix = SentenceFix(correctedSentence: "Voy al gimnasio.", mistake: " ", reason: "", source: .onDevice)

        XCTAssertFalse(fix.foundMistake)
    }
}
