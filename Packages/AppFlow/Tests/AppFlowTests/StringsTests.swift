import XCTest
@testable import AppFlow

final class StringsTests: XCTestCase {
    func test_catalog_readsTheTextFromTheCatalog() {
        XCTAssertEqual(String(localized: .catalog("launch.error.title")), "Jody can't reach saymode")
    }
}
