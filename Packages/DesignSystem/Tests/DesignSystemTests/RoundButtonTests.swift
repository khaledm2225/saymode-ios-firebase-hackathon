import XCTest
@testable import DesignSystem

final class RoundButtonTests: XCTestCase {
    func test_prominentRoundButton_isBubblegumWithInk() {
        let look = RoundStickerAppearance(isEnabled: true, isProminent: true)

        XCTAssertEqual(look.fill, .bubblegum)
        XCTAssertEqual(look.line, .ink)
        XCTAssertEqual(look.label, .ink)
        XCTAssertTrue(look.castsShadow)
    }

    func test_disabledProminentRoundButton_looksLikeAnyDisabledButton() {
        XCTAssertEqual(RoundStickerAppearance(isEnabled: false, isProminent: true), RoundStickerAppearance(isEnabled: false))
    }
}
