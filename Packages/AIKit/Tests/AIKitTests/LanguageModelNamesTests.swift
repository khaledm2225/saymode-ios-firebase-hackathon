import XCTest
import Domain
@testable import AIKit

final class LanguageModelNamesTests: XCTestCase {
    func test_locale_usesTheLanguageCodeForEachLanguage() {
        XCTAssertEqual(Language.english.locale.identifier, "en")
        XCTAssertEqual(Language.spanish.locale.identifier, "es")
        XCTAssertEqual(Language.french.locale.identifier, "fr")
        XCTAssertEqual(Language.german.locale.identifier, "de")
    }

    func test_englishName_isTheNameAModelReadsInAPrompt() {
        XCTAssertEqual(Language.allCases.map(\.englishName), ["English", "Spanish", "French", "German"])
    }
}
