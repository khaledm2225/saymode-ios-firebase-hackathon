import XCTest
@testable import HomeFeature

final class StringsTests: XCTestCase {
    func test_catalog_readsTheTextFromTheCatalog() {
        XCTAssertEqual(String(localized: .catalog("home.progress.title")), "Your progress")
    }
}
