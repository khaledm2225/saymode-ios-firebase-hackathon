import FirebaseKit
import UIKit

/// App-wide setup that has to happen once, at launch, before any screen exists.
final class AppDelegate: NSObject, UIApplicationDelegate {
    private let keyboardDismisser = KeyboardDismisser()

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        FirebaseSetup.start()
        keyboardDismisser.watchForWindows()
        return true
    }
}
