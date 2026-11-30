import XCTest
@testable import OnboardingFeature

final class StringsTests: XCTestCase {
    func test_catalog_fillsInTheLanguageName() {
        XCTAssertEqual(String(localized: .catalog("onboarding.level.title \("Spanish")")), "What's your Spanish level?")
    }
}
