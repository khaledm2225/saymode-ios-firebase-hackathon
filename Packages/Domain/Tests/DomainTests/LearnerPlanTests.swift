import XCTest
import Domain

final class LearnerPlanTests: XCTestCase {
    func test_init_keepsTheAnswers() throws {
        let plan = try LearnerPlan(name: "Sarah", learningLanguage: .spanish, ownLanguage: .english, level: .beginner, goals: [.travel])

        XCTAssertEqual(plan.name, "Sarah")
        XCTAssertEqual(plan.learningLanguage, .spanish)
        XCTAssertEqual(plan.ownLanguage, .english)
        XCTAssertEqual(plan.level, .beginner)
        XCTAssertEqual(plan.goals, [.travel])
    }

    func test_init_trimsTheName() throws {
        let plan = try makePlan(name: "  Sarah \n")

        XCTAssertEqual(plan.name, "Sarah")
    }

    func test_init_hasNoName_whenTheNameIsBlankOrSkipped() throws {
        XCTAssertNil(try makePlan(name: "   ").name)
        XCTAssertNil(try makePlan(name: nil).name)
    }

    func test_init_throwsNameTooLong_whenTheNameIsOverTheLimit() {
        let longName = String(repeating: "a", count: LearnerPlan.maxNameLength + 1)

        XCTAssertThrowsError(try makePlan(name: longName)) { error in
            XCTAssertEqual(error as? LearnerPlanError, .nameTooLong)
        }
    }

    func test_init_throwsSameLanguages_whenTheUserLearnsTheirOwnLanguage() {
        XCTAssertThrowsError(
            try LearnerPlan(name: nil, learningLanguage: .french, ownLanguage: .french, level: .advanced, goals: [.work])
        ) { error in
            XCTAssertEqual(error as? LearnerPlanError, .sameLanguages)
        }
    }

    func test_init_throwsNoGoals_whenNoGoalIsPicked() {
        XCTAssertThrowsError(
            try LearnerPlan(name: nil, learningLanguage: .french, ownLanguage: .german, level: .advanced, goals: [])
        ) { error in
            XCTAssertEqual(error as? LearnerPlanError, .noGoals)
        }
    }

    private func makePlan(name: String?) throws -> LearnerPlan {
        try LearnerPlan(name: name, learningLanguage: .spanish, ownLanguage: .english, level: .beginner, goals: [.travel])
    }
}
