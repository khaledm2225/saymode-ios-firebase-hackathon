import XCTest
import Domain
@testable import SpeechKit

final class VoiceLanguageTagTests: XCTestCase {
    func test_voiceLanguageTag_namesOneLanguageAndRegionForEachLanguage() {
        XCTAssertEqual(Language.english.voiceLanguageTag, "en-US")
        XCTAssertEqual(Language.spanish.voiceLanguageTag, "es-ES")
        XCTAssertEqual(Language.french.voiceLanguageTag, "fr-FR")
        XCTAssertEqual(Language.german.voiceLanguageTag, "de-DE")
    }
}
