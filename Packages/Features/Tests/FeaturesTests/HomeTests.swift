import XCTest
@testable import Features

final class DayPartTests: XCTestCase {
    func test_init_isMorning_from5To11() {
        XCTAssertEqual(DayPart(hour: 5), .morning)
        XCTAssertEqual(DayPart(hour: 11), .morning)
    }

    func test_init_isAfternoon_from12To16() {
        XCTAssertEqual(DayPart(hour: 12), .afternoon)
        XCTAssertEqual(DayPart(hour: 16), .afternoon)
    }

    func test_init_isEvening_from17To4() {
        XCTAssertEqual(DayPart(hour: 17), .evening)
        XCTAssertEqual(DayPart(hour: 23), .evening)
        XCTAssertEqual(DayPart(hour: 0), .evening)
        XCTAssertEqual(DayPart(hour: 4), .evening)
    }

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
