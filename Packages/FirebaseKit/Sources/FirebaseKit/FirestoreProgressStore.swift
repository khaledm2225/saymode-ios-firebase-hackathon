import Domain
import FirebaseFirestore
import Foundation

/// Turns a progress summary into the fields of its `Progress` document, and back.
enum ProgressDocument {
    static func fields(for summary: ProgressSummary, userID: String) -> [String: Any] {
        ["uid": userID, "summary": summary.text, "source": summary.source.storedName]
    }

    /// - Parameter addedAt: The time the server wrote the document.
    static func summary(from fields: [String: Any], addedAt: Date?) -> ProgressSummary? {
        guard let text = fields["summary"] as? String, !text.isEmpty,
              let source = (fields["source"] as? String).flatMap(AnswerSource.init(storedName:)),
              let addedAt
        else { return nil }
        return ProgressSummary(text: text, addedAt: addedAt, source: source)
    }
}

extension AnswerSource {
    var storedName: String {
        switch self {
        case .onDevice: "onDevice"
        case .cloud: "cloud"
        }
    }

    init?(storedName: String) {
        switch storedName {
        case "onDevice": self = .onDevice
        case "cloud": self = .cloud
        default: return nil
        }
    }
}

/// Keeps the progress summaries in Cloud Firestore, in the `Progress` collection.
/// Each document carries its owner's ID, and the security rules let a user read and delete only their own.
public struct FirestoreProgressStore: ProgressStoring {
    public init() {}

    public func save(_ summary: ProgressSummary) async throws {
        let userID = try await SilentSignIn.firebase.userID()
        var fields = ProgressDocument.fields(for: summary, userID: userID)
        fields["addedAt"] = FieldValue.serverTimestamp()
        try await collection.addDocument(data: fields)
    }

    public func latestSummary() async throws -> ProgressSummary? {
        try await ownDocuments()
            .compactMap { ProgressDocument.summary(from: $0.data(), addedAt: ($0.data()["addedAt"] as? Timestamp)?.dateValue()) }
            .max { $0.addedAt < $1.addedAt }
    }

    public func deleteAllSummaries() async throws {
        for document in try await ownDocuments() {
            try await document.reference.delete()
        }
    }

    private var collection: CollectionReference {
        Firestore.firestore().collection("Progress")
    }

    /// One equality filter needs no extra index. A user has few summaries, so the newest is picked on the phone.
    private func ownDocuments() async throws -> [QueryDocumentSnapshot] {
        let userID = try await SilentSignIn.firebase.userID()
        return try await collection.whereField("uid", isEqualTo: userID).getDocuments(source: .server).documents
    }
}
