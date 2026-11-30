import XCTest
@testable import SharedUI

final class StringsTests: XCTestCase {
    func test_catalog_readsTheTextFromTheCatalog() {
        XCTAssertEqual(String(localized: .catalog("fix.title")), "Fix my sentence")
    }

    func test_sharedText_readsEachTextFromTheCatalog() {
        XCTAssertEqual(String(localized: SharedText.fixSentenceTitle), "Fix my sentence")
        XCTAssertEqual(String(localized: SharedText.explainWordTitle), "Explain a word")
        XCTAssertEqual(String(localized: SharedText.fixCardLabel), "JODY FIXED IT")
        XCTAssertEqual(String(localized: SharedText.fixCardYouWrote), "You wrote")
    }
}
