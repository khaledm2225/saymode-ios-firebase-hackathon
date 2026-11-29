import FirebaseRemoteConfig
import Foundation

public enum CloudModelError: Error, Equatable {
    /// Remote Config has no value for the cloud model's name, so no cloud model can be picked.
    case nameMissingInRemoteConfig
}

/// Reads the cloud model's name. The name lives only in Remote Config, never in the app,
/// so the model can be changed from the Firebase console with no app update.
struct CloudModelNameReader: Sendable {
    /// The value stored for the model's name, or an empty string when there is none.
    let storedName: @Sendable () async -> String

    func modelName() async throws -> String {
        let name = await storedName().trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { throw CloudModelError.nameMissingInRemoteConfig }
        return name
    }
}

extension CloudModelNameReader {
    static let remoteConfigKey = "cloud_model_name"

    static let remoteConfig = CloudModelNameReader {
        let config = RemoteConfig.remoteConfig()
        // A failed fetch is fine when an earlier value is already saved on the iPhone.
        _ = try? await config.fetchAndActivate()
        return config.configValue(forKey: remoteConfigKey).stringValue
    }
}
