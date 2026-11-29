import XCTest
import Domain
@testable import FirebaseKit

final class LearnerPlanDocumentTests: XCTestCase {
    func test_fields_holdEveryAnswerAsPlainValues() throws {
        let plan = try LearnerPlan(name: "Sarah", learningLanguage: .spanish, ownLanguage: .english, level: .beginner, goals: [.travel, .work])

        let fields = LearnerPlanDocument.fields(for: plan)

        XCTAssertEqual(fields["name"] as? String, "Sarah")
        XCTAssertEqual(fields["learningLanguage"] as? String, "spanish")
        XCTAssertEqual(fields["ownLanguage"] as? String, "english")
        XCTAssertEqual(fields["level"] as? String, "beginner")
        XCTAssertEqual(fields["goals"] as? [String], ["travel", "work"])
    }

    func test_fields_leaveTheNameOut_whenTheUserSkippedIt() throws {
        let plan = try LearnerPlan(name: nil, learningLanguage: .spanish, ownLanguage: .english, level: .beginner, goals: [.travel])

        XCTAssertNil(LearnerPlanDocument.fields(for: plan)["name"])
    }

    func test_plan_readsBackWhatWasSaved() throws {
        let plan = try LearnerPlan(name: "Sarah", learningLanguage: .german, ownLanguage: .french, level: .advanced, goals: [.interviews])

        XCTAssertEqual(LearnerPlanDocument.plan(from: LearnerPlanDocument.fields(for: plan)), plan)
    }

    func test_plan_isNil_whenAFieldIsMissingOrUnknown() {
        XCTAssertNil(LearnerPlanDocument.plan(from: [:]))
        XCTAssertNil(LearnerPlanDocument.plan(from: [
            "learningLanguage": "klingon", "ownLanguage": "english", "level": "beginner", "goals": ["travel"]
        ]))
    }

    func test_plan_isNil_whenTheSavedAnswersBreakTheRules() {
        XCTAssertNil(LearnerPlanDocument.plan(from: [
            "learningLanguage": "english", "ownLanguage": "english", "level": "beginner", "goals": ["travel"]
        ]))
    }
}
