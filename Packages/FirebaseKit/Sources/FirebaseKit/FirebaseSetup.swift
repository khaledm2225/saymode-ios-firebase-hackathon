import FirebaseAppCheck
import FirebaseCore
import FirebaseRemoteConfig

/// Starts Firebase for the app. Call it once at launch, before anything else uses Firebase.
public enum FirebaseSetup {
    public static func start() {
        // App Check goes first, so every Firebase call carries proof that it comes from the real app.
        AppCheck.setAppCheckProviderFactory(appCheckProviderFactory())
        FirebaseApp.configure()
        fetchRemoteConfigWithoutWaitingInDebug()
    }

    private static func fetchRemoteConfigWithoutWaitingInDebug() {
        #if DEBUG
        // Remote Config keeps a fetched value for 12 hours by default. In debug builds a console change shows at once.
        let settings = RemoteConfigSettings()
        settings.minimumFetchInterval = 0
        RemoteConfig.remoteConfig().configSettings = settings
        #endif
    }

    private static func appCheckProviderFactory() -> any AppCheckProviderFactory {
        #if DEBUG
        // The simulator cannot attest, so debug builds use a debug token registered in the Firebase console.
        AppCheckDebugProviderFactory()
        #else
        AppAttestProviderFactory()
        #endif
    }
}

private final class AppAttestProviderFactory: NSObject, AppCheckProviderFactory {
    func createProvider(with app: FirebaseApp) -> (any AppCheckProvider)? {
        AppAttestProvider(app: app)
    }
}
