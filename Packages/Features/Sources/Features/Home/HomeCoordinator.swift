import Observation

/// The features Home's cards push inside the Home tab.
public enum HomeRoute: Hashable, Sendable {
    case fixSentence
    case explainWord
}

/// Decides what the Home tab shows on top of Home.
@MainActor
@Observable
public final class HomeCoordinator {
    public var path: [HomeRoute] = []
    /// The chat opens full screen over the tab bar, so it is not part of the path.
    public var isChatOpen = false

    public init() {}

    public func open(_ route: HomeRoute) {
        path.append(route)
    }

    public func goBack() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }

    public func openChat() {
        isChatOpen = true
    }

    public func closeChat() {
        isChatOpen = false
    }
}
