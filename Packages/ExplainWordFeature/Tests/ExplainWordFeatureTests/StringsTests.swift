import XCTest
@testable import ExplainWordFeature

final class StringsTests: XCTestCase {
    func test_catalog_fillsInTheLanguageName() {
        XCTAssertEqual(String(localized: .catalog("word.jody \("Spanish")")), "Give me any Spanish word.")
    }
}
