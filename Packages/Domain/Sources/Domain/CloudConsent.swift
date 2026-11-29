/// Whether the user allowed their text to be sent to the cloud model.
public protocol CloudConsent: Sendable {
    var isCloudAllowed: Bool { get }
}
