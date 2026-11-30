import XCTest
@testable import ChatFeature

final class StringsTests: XCTestCase {
    func test_catalog_namesTheLanguageOnThePhraseLabel() {
        XCTAssertEqual(String(localized: .phraseLabel(languageName: "Spanish")), "Say it in Spanish")
    }

    func test_catalog_namesTheSpeakerButton_beforeAndWhileItReads() {
        XCTAssertEqual(String(localized: .catalog("chat.readAloud")), "Read aloud")
        XCTAssertEqual(String(localized: .catalog("chat.readAloud.stop")), "Stop reading")
    }
}
