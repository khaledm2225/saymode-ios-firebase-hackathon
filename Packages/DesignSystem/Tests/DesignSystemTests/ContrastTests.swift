import UIKit
import XCTest
@testable import DesignSystem

@MainActor
final class ContrastTests: XCTestCase {
    /// Pairs checked in design-tokens.json. The ground is measured on its lightest layer, groundTop.
    private let pairs: [(name: String, foreground: DSColor, background: DSColor)] = [
        ("creamOnGround", .text, .groundTop),
        ("mutedOnGround", .muted, .groundTop),
        ("mutedOnSurface", .muted, .surface),
        ("sunOnGround", .sun, .groundTop),
        ("bubblegumOnGround", .bubblegum, .groundTop),
        ("inkOnSun", .ink, .sun),
        ("inkOnBubblegum", .ink, .bubblegum),
        ("inkOnPopBlue", .ink, .popBlue)
    ]

    func test_contrastRatios_matchDesignTokensFile() throws {
        let file = try TokenFile()
        for pair in pairs {
            let ratio = try contrast(pair.foreground, on: pair.background)
            XCTAssertEqual(ratio, try file.number("contrast.\(pair.name)"), accuracy: 0.06, pair.name)
        }
    }

    func test_everyTextPair_passesWCAGLevelAA() throws {
        for pair in pairs {
            let ratio = try contrast(pair.foreground, on: pair.background)
            XCTAssertGreaterThanOrEqual(ratio, 4.5, "\(pair.name) is below 4.5:1")
        }
    }

    func test_everyEnabledButtonLabel_passesWCAGLevelAA_onItsFill() throws {
        for kind in StickerButtonKind.allCases {
            let look = StickerButtonAppearance(kind: kind, isEnabled: true)
            XCTAssertGreaterThanOrEqual(try contrast(look.label, on: look.fill), 4.5, "\(kind) label")
        }
    }

    func test_everySelectableCardText_passesWCAGLevelAA_onItsFill() throws {
        for state in [SelectableCardState.unselected, .selected] {
            let look = SelectableCardAppearance(state: state)
            XCTAssertGreaterThanOrEqual(try contrast(look.title, on: look.fill), 4.5, "\(state) title")
            XCTAssertGreaterThanOrEqual(try contrast(look.subtitle, on: look.fill), 4.5, "\(state) subtitle")
        }
    }

    func test_backButtonIcon_passesWCAGLevelAA_onItsFill() throws {
        let look = RoundStickerAppearance(isEnabled: true)
        XCTAssertGreaterThanOrEqual(try contrast(look.label, on: look.fill), 4.5)
    }

    func test_contrastRatio_ofBlackOnWhite_is21() {
        XCTAssertEqual(ContrastRatio.between(.black, .white), 21, accuracy: 0.001)
    }

    func test_contrastRatio_isTheSameInBothOrders() {
        XCTAssertEqual(ContrastRatio.between(.red, .white), ContrastRatio.between(.white, .red), accuracy: 0.0001)
    }

    private func contrast(_ foreground: DSColor, on background: DSColor) throws -> Double {
        ContrastRatio.between(try XCTUnwrap(foreground.uiColor), try XCTUnwrap(background.uiColor))
    }
}
