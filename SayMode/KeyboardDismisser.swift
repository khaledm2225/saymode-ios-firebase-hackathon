import UIKit

/// Closes the keyboard when the user taps anywhere outside a text field, on every screen of the app.
/// It lives on the window, because a window also holds sheets and full screen covers.
@MainActor
final class KeyboardDismisser: NSObject, UIGestureRecognizerDelegate {
    /// Starts adding the tap to each window as it becomes the key window.
    func watchForWindows() {
        NotificationCenter.default.addObserver(
            self, selector: #selector(windowBecameKey), name: UIWindow.didBecomeKeyNotification, object: nil
        )
    }

    @objc private func windowBecameKey(_ notification: Notification) {
        guard let window = notification.object as? UIWindow, !hasTap(on: window) else { return }
        let tap = UITapGestureRecognizer(target: self, action: #selector(closeKeyboard))
        // The tap only watches. Buttons, fields and scrolling keep working as before.
        tap.cancelsTouchesInView = false
        tap.delegate = self
        window.addGestureRecognizer(tap)
    }

    private func hasTap(on window: UIWindow) -> Bool {
        window.gestureRecognizers?.contains { $0.delegate === self } ?? false
    }

    @objc private func closeKeyboard(_ tap: UITapGestureRecognizer) {
        tap.view?.endEditing(true)
    }

    /// A tap inside a text field must keep the keyboard, so the user can move the cursor.
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        !Self.isInsideTextInput(touch.view)
    }

    func gestureRecognizer(
        _ gestureRecognizer: UIGestureRecognizer,
        shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer
    ) -> Bool {
        true
    }

    private static func isInsideTextInput(_ view: UIView?) -> Bool {
        var current = view
        while let candidate = current {
            if candidate is UITextInput { return true }
            current = candidate.superview
        }
        return false
    }
}
