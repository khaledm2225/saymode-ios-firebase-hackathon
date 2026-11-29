import XCTest
@testable import FirebaseKit

final class SilentSignInTests: XCTestCase {
    func test_userID_returnsTheSignedInUsersID_withoutSigningInAgain() async throws {
        let signIn = SilentSignIn(
            signedInUserID: { "existing-user" },
            signInAnonymously: { XCTFail("Must not sign in again"); return "new-user" }
        )

        let userID = try await signIn.userID()

        XCTAssertEqual(userID, "existing-user")
    }

    func test_userID_signsInAnonymously_whenNobodyIsSignedIn() async throws {
        let signIn = SilentSignIn(signedInUserID: { nil }, signInAnonymously: { "new-user" })

        let userID = try await signIn.userID()

        XCTAssertEqual(userID, "new-user")
    }

    func test_userID_passesOnTheSignInError() async {
        let signIn = SilentSignIn(signedInUserID: { nil }, signInAnonymously: { throw SampleError() })

        do {
            _ = try await signIn.userID()
            XCTFail("Expected the sign in error")
        } catch {
            XCTAssertTrue(error is SampleError)
        }
    }
}

private struct SampleError: Error {}
