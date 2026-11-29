import Domain
import FoundationModels

protocol OnDeviceAvailability: Sendable {
    /// True when the on-device model is ready and can work in every one of these languages.
    func isAvailable(for languages: Set<Language>) -> Bool
}

/// Asks Apple's on-device model itself.
struct AppleOnDeviceAvailability: OnDeviceAvailability {
    func isAvailable(for languages: Set<Language>) -> Bool {
        let model = SystemLanguageModel.default
        return model.isAvailable && languages.allSatisfy { model.supportsLocale($0.locale) }
    }
}
