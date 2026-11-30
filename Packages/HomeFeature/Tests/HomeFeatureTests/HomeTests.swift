import XCTest
import Domain
@testable import HomeFeature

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

    func test_openChat_thenCloseChat_showsAndHidesTheChat() {
        let coordinator = HomeCoordinator()

        coordinator.openChat()
        XCTAssertTrue(coordinator.isChatOpen)

        coordinator.closeChat()
        XCTAssertFalse(coordinator.isChatOpen)
    }
}

final class ChatOpenerTests: XCTestCase {
    func test_question_isWrittenInTheGivenLanguage() {
        XCTAssertEqual(ChatOpener.question(in: .spanish, at: .morning), "¿Qué tal tu mañana?")
        XCTAssertEqual(ChatOpener.question(in: .english, at: .evening), "How is your evening going?")
    }

    func test_question_isWrittenInTheLearnersOwnLanguage_forABeginner() {
        XCTAssertEqual(ChatOpener.question(for: plan(.beginner), at: .morning), "How is your morning going?")
    }

    func test_question_isWrittenInTheLanguageBeingLearned_forTheOtherLevels() {
        XCTAssertEqual(ChatOpener.question(for: plan(.intermediate), at: .morning), "¿Qué tal tu mañana?")
        XCTAssertEqual(ChatOpener.question(for: plan(.advanced), at: .evening), "¿Qué tal tu noche?")
    }

    func test_question_existsForEveryLanguageAndDayPart() {
        for language in Language.allCases {
            for dayPart in [DayPart.morning, .afternoon, .evening] {
                XCTAssertFalse(ChatOpener.question(in: language, at: dayPart).isEmpty)
            }
        }
    }

    private func plan(_ level: Level) -> LearnerPlan {
        try! LearnerPlan(name: nil, learningLanguage: .spanish, ownLanguage: .english, level: level, goals: [.travel])
    }
}
