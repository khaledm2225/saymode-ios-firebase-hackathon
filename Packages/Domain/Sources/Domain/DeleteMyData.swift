/// The user's hidden account. It exists only to keep their saved data apart from everyone else's.
public protocol UserAccount: Sendable {
    func delete() async throws
}

/// Deletes everything saymode saved about the user.
public struct DeleteMyDataUseCase: Sendable {
    private let planStore: any LearnerPlanStoring
    private let progressStore: any ProgressStoring
    private let account: any UserAccount
    private let consent: any CloudConsent

    public init(planStore: any LearnerPlanStoring, progressStore: any ProgressStoring,
                account: any UserAccount, consent: any CloudConsent) {
        self.planStore = planStore
        self.progressStore = progressStore
        self.account = account
        self.consent = consent
    }

    /// The account goes last: the server only lets a signed in user delete their own documents.
    /// If a step fails, the steps after it don't run, so the user can try again and nothing is left behind.
    public func deleteEverything() async throws {
        try await progressStore.deleteAllSummaries()
        try await planStore.deletePlan()
        try await account.delete()
        consent.forgetChoice()
    }
}
