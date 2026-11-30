import UIKit
import XCTest
@testable import DesignSystem

@MainActor
final class ColorTokenTests: XCTestCase {
    private let dark = UITraitCollection(userInterfaceStyle: .dark)
    private let light = UITraitCollection(userInterfaceStyle: .light)

    /// Each color token and the design-tokens.json path of its value.
    private let expectations: [(token: DSColor, path: String)] = [
        (.groundTop, "color.dark.ground.top"),
        (.groundMid, "color.dark.ground.mid"),
        (.groundBottom, "color.dark.ground.bottom"),
        (.surface, "color.dark.surface"),
        (.raised, "color.dark.raised"),
        (.edge, "color.dark.edge"),
        (.field, "color.dark.field"),
        (.text, "color.dark.text"),
        (.line, "color.dark.line"),
        (.shadow, "color.dark.shadow"),
        (.muted, "color.dark.muted"),
        (.sunTint, "color.dark.sunTint"),
        (.sun, "color.accent.sun"),
        (.bubblegum, "color.accent.bubblegum"),
        (.popBlue, "color.accent.popBlue"),
        (.ink, "color.accent.ink"),
        (.vignette, "color.dark.ground.vignette.color")
    ]

    func test_everyColorToken_matchesDesignTokensFile() throws {
        let file = try TokenFile()
        for expectation in expectations {
            let resolved = try resolve(expectation.token, in: dark)
            XCTAssertEqual(resolved, try file.string(expectation.path).uppercased(), "\(expectation.token)")
        }
    }

    /// The app is dark only. A color that changed with the system appearance would bring a second theme back.
    func test_everyColorToken_isTheSame_whateverTheSystemAppearance() throws {
        for token in DSColor.allCases {
            XCTAssertEqual(try resolve(token, in: light), try resolve(token, in: dark), "\(token)")
        }
    }

    func test_speechBubble_isWhite() throws {
        XCTAssertEqual(try resolve(.bubble, in: dark), "#FFFFFF")
    }

    func test_everyColorToken_isCovered() {
        let tested = Set(expectations.map(\.token)).union([.bubble])
        XCTAssertEqual(tested, Set(DSColor.allCases))
    }

    private func resolve(_ token: DSColor, in traits: UITraitCollection) throws -> String {
        let color = try XCTUnwrap(token.uiColor, "No color asset for \(token)")
        return color.resolvedColor(with: traits).hexString
    }
}
