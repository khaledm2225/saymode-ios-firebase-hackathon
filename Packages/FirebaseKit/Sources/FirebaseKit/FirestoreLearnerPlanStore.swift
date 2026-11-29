import Domain
import FirebaseFirestore

/// Keeps the learner plan in Cloud Firestore, in the document `Users/{uid}`.
/// The security rules let a user read and write only the document named after their own ID.
public struct FirestoreLearnerPlanStore: LearnerPlanStoring {
    public init() {}

    public func save(_ plan: LearnerPlan) async throws {
        var fields = LearnerPlanDocument.fields(for: plan)
        fields["updatedAt"] = FieldValue.serverTimestamp()
        try await document().setData(fields)
    }

    public func savedPlan() async throws -> LearnerPlan? {
        // The server is the source of truth, so the plan is never read from the local cache.
        let snapshot = try await document().getDocument(source: .server)
        return snapshot.data().flatMap(LearnerPlanDocument.plan(from:))
    }

    public func deletePlan() async throws {
        try await document().delete()
    }

    private func document() async throws -> DocumentReference {
        let userID = try await SilentSignIn.firebase.userID()
        return Firestore.firestore().collection("Users").document(userID)
    }
}
