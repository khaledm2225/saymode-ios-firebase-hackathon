import XCTest
@testable import Features

final class StringsTests: XCTestCase {
    func test_features_readsTheTextFromTheCatalog() {
        XCTAssertEqual(String(localized: .features("fix.title")), "Fix my sentence")
    }

    func test_features_fillsInTheLanguageName() {
        XCTAssertEqual(String(localized: .features("onboarding.level.title \("Spanish")")), "What's your Spanish level?")
    }

    func test_features_namesTheLanguageOnThePhraseLabel() {
        XCTAssertEqual(String(localized: .features("chat.phrase.label \("Spanish")")), "Say it in Spanish")
    }
}
