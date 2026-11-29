import XCTest
import Domain

@MainActor
final class DeleteMyDataUseCaseTests: XCTestCase {
    private let log = DeletionLog()

    func test_deleteEverything_deletesTheProgress_thePlan_thenTheAccount_andForgetsTheCloudChoice() async throws {
        try await makeUseCase().deleteEverything()

        XCTAssertEqual(log.steps, ["progress", "plan", "account", "consent"])
    }

    func test_deleteEverything_keepsTheAccount_whenDeletingTheDataFails() async {
        log.failingStep = "plan"

        do {
            try await makeUseCase().deleteEverything()
            XCTFail("Expected the failure")
        } catch {
            XCTAssertEqual(log.steps, ["progress"])
        }
    }

    private func makeUseCase() -> DeleteMyDataUseCase {
        DeleteMyDataUseCase(planStore: log, progressStore: log, account: log, consent: log)
    }
}

/// Plays every part that holds user data, and writes down the order they were emptied in.
final class DeletionLog: LearnerPlanStoring, ProgressStoring, UserAccount, CloudConsent, @unchecked Sendable {
    struct Failure: Error {}

    var failingStep: String?
    private(set) var steps: [String] = []
    let isCloudAllowed = true

    private func record(_ step: String) throws {
        if step == failingStep { throw Failure() }
        steps.append(step)
    }

    func deleteAllSummaries() async throws { try record("progress") }
    func deletePlan() async throws { try record("plan") }
    func delete() async throws { try record("account") }
    func forgetChoice() { steps.append("consent") }

    func save(_ plan: LearnerPlan) async throws {}
    func savedPlan() async throws -> LearnerPlan? { nil }
    func save(_ summary: ProgressSummary) async throws {}
    func latestSummary() async throws -> ProgressSummary? { nil }
    func allowCloud() {}
}
