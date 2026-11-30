import XCTest
@testable import ChatFeature

final class StringsTests: XCTestCase {
    func test_catalog_namesTheLanguageOnThePhraseLabel() {
        XCTAssertEqual(String(localized: .catalog("chat.phrase.label \("Spanish")")), "Say it in Spanish")
    }
}
