import Domain
import Foundation

/// Remembers on this iPhone that the user allowed cloud answers.
nonisolated struct UserDefaultsCloudConsent: CloudConsent {
    private static let key = "cloudAnswersAllowed"

    var isCloudAllowed: Bool {
        UserDefaults.standard.bool(forKey: Self.key)
    }

    func allowCloud() {
        UserDefaults.standard.set(true, forKey: Self.key)
    }

    func forgetChoice() {
        UserDefaults.standard.removeObject(forKey: Self.key)
    }
}
