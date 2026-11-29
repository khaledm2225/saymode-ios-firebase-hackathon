/// Whether the user allowed their text to be sent to the cloud model.
public protocol CloudConsent: Sendable {
    var isCloudAllowed: Bool { get }

    /// Records that the user said yes. It stays yes on later launches.
    func allowCloud()
}
