import Domain
import FirebaseAuth

/// Gives the user a hidden ID with no screen, no email and no password.
/// The ID keeps their saved data apart from everyone else's, and Firebase only answers signed in users.
struct SilentSignIn: Sendable {
    /// The ID of the user who is already signed in on this iPhone, if there is one.
    let signedInUserID: @Sendable () -> String?
    let signInAnonymously: @Sendable () async throws -> String

    func userID() async throws -> String {
        if let userID = signedInUserID() { return userID }
        return try await signInAnonymously()
    }
}

extension SilentSignIn {
    static let firebase = SilentSignIn(
        signedInUserID: { Auth.auth().currentUser?.uid },
        signInAnonymously: { try await Auth.auth().signInAnonymously().user.uid }
    )
}

/// The user's hidden Firebase account.
public struct FirebaseUserAccount: UserAccount {
    public init() {}

    /// Deletes the anonymous user. The next thing the app saves gets a new hidden ID.
    public func delete() async throws {
        try await Auth.auth().currentUser?.delete()
    }
}
