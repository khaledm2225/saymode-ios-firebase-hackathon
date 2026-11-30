import XCTest
@testable import FixSentenceFeature

final class StringsTests: XCTestCase {
    func test_catalog_readsTheTextFromTheCatalog() {
        XCTAssertEqual(String(localized: .catalog("fix.button")), "Fix it")
    }
}
