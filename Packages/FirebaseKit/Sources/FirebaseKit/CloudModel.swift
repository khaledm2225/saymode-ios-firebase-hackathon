import FirebaseAILogic
import FoundationModels

/// The cloud model saymode falls back to when the on-device model can't answer.
public enum CloudModel {
    /// Gemini, reached through Firebase AI Logic. No AI key ships in the app.
    /// The model's name comes from Remote Config on every call.
    /// Each request carries a new limited-use App Check token, because the console enforces replay protection.
    public static func gemini() async throws -> some LanguageModel {
        // The Firebase project only answers signed in users, so the user gets their hidden ID first.
        _ = try await SilentSignIn.firebase.userID()
        let name = try await CloudModelNameReader.remoteConfig.modelName()
        return FirebaseAI.firebaseAI(backend: .googleAI(), useLimitedUseAppCheckTokens: true)
            .geminiLanguageModel(name: name)
    }
}
