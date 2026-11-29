import XCTest
@testable import AIKit

final class RunawayTextTests: XCTestCase {
    func test_isRunaway_isFalse_forAShortMessage() {
        XCTAssertFalse("¡Qué bien! ¿Vas al gimnasio todos los días?".isRunaway(maxLength: 300))
    }

    func test_isRunaway_isTrue_whenTheTextIsOverTheLimit() {
        XCTAssertTrue(String(repeating: "a", count: 301).isRunaway(maxLength: 300))
    }

    func test_isRunaway_isTrue_whenASentenceComes3Times() {
        XCTAssertTrue("¿Cómo fue tu día hoy? ¿Cómo fue tu día hoy? ¿Cómo fue tu día hoy?".isRunaway(maxLength: 300))
    }

    func test_isRunaway_isFalse_whenASentenceComesTwice() {
        XCTAssertFalse("Muy bien. Muy bien. ¿Y después?".isRunaway(maxLength: 300))
    }
}
