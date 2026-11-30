import XCTest
@testable import SettingsFeature

final class StringsTests: XCTestCase {
    func test_catalog_readsTheTextFromTheCatalog() {
        XCTAssertEqual(String(localized: .catalog("settings.delete.title")), "Delete my data")
    }
}
