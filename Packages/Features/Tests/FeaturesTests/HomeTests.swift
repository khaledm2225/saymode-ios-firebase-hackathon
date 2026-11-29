import XCTest
import Domain
@testable import Features

final class GreetingTests: XCTestCase {
    func test_greeting_usesTheName_whenThereIsOne() {
        XCTAssertEqual(String(localized: DayPart.morning.greeting(for: "Sarah")), "Good morning, Sarah")
        XCTAssertEqual(String(localized: DayPart.evening.greeting(for: "Sarah")), "Good evening, Sarah")
    }

    func test_greeting_standsAlone_withoutAName() {
        XCTAssertEqual(String(localized: DayPart.afternoon.greeting(for: nil)), "Good afternoon")
    }
}

@MainActor
final class HomeCoordinatorTests: XCTestCase {
    func test_open_pushesTheFeature() {
        let coordinator = HomeCoordinator()

        coordinator.open(.fixSentence)

        XCTAssertEqual(coordinator.path, [.fixSentence])
    }

    func test_goBack_closesTheFeatureOnTop() {
        let coordinator = HomeCoordinator()
        coordinator.open(.fixSentence)

        coordinator.goBack()

        XCTAssertTrue(coordinator.path.isEmpty)
    }
}
