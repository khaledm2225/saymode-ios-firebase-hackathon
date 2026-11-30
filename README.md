# saymode

saymode is a hybrid AI language tutor for iPhone. Jody, the tutor, fixes your sentences, explains new words and chats with you about your day, in the language you are learning.

Quick answers run on the iPhone with Apple's on-device model. When that model can't answer, Gemini answers in the cloud through Firebase AI Logic. Every answer shows a small badge that says who wrote it: On device or Cloud.

Built for the Firebase #BuildHybridAI 2026 hackathon, iOS track.

## Why it matters

People who learn a language need many small corrections every day, and they need them fast and in private.

- Fast and private first. A fix or a word explanation is written on the iPhone, so the text never leaves it and it works without a connection.
- Always an answer. When the on-device model is missing, does not support the language, refuses, or takes too long, the same request goes to Gemini.
- Honest about it. The app asks once before any text goes to the cloud, and every answer carries its badge.

## What it does

- Onboarding: an optional name, the language you learn, your own language, your level and your goals. English, Spanish, French and German.
- Fix my sentence: write a sentence, get the fix and the reason in your own language.
- Explain a word: get the meaning, an example and the written pronunciation.
- Chat with Jody: Jody starts the chat, replies like a friend, and fixes your mistakes in a "Jody fixed it" card.
- Progress on Home: after a chat, the AI writes a short summary of how it went.
- Delete my data: one row in Settings deletes everything saved about you.

There is no sign up. Firebase Authentication signs each user in anonymously at first use, only to keep their saved data private.

## How hybrid inference works

```
            a request (fix, explain, chat, summary)
                          │
              HybridGenerator (AIKit)
                          │
     on-device model available for both languages?
            │ yes                          │ no
   Apple SystemLanguageModel               │
   through LanguageModelSession            │
            │                              │
   answer usable and in time? ── no ──────►│
            │ yes                          ▼
            │                 user allowed the cloud? ── no ──► ask once
            │                              │ yes
            │                 GeminiLanguageModel (Firebase AI Logic)
            │                 through LanguageModelSession
            ▼                              ▼
       badge: On device               badge: Cloud
```

- Both models run through Apple's `LanguageModelSession`, so one code path asks for a typed `@Generable` answer from either one.
- The cloud model comes from `FirebaseAI.firebaseAI(backend: .googleAI(), useLimitedUseAppCheckTokens: true).geminiLanguageModel(name:)`.
- The model name is read from Remote Config (`cloud_model_name`) on every cloud request. The app holds no model name.
- App Check protects every cloud call, with replay protection. No AI key ships in the app.
- The router sets the badge, never the model, so the badge cannot be wrong.
- The on-device model gets an answer length cap and a time limit. A busy cloud model is retried.
- The user's text always goes in the prompt and the rules in the instructions, so typed text cannot rewrite the rules.

## Firebase products used

- Firebase AI Logic: Gemini in the cloud, as the fallback of the hybrid router.
- App Check: App Attest in release builds, the debug provider in debug builds.
- Remote Config: the cloud model name.
- Authentication: silent anonymous sign in.
- Cloud Firestore: the onboarding answers (`Users`) and the progress summaries (`Progress`). The rules in `firestore.rules` let a user read and write only their own documents.

## Architecture

Clean Architecture in local Swift packages. Dependencies point inward only, and the package manifests enforce it.

```
                     App  (composition root)
                      │
   ┌──────────────────┼───────────────┬──────────────┐
AppFlow             AIKit          FirebaseKit    DesignSystem
(coordinator,    (hybrid router)  (Firebase SDK)  (tokens, components)
 tab bar)             │               │
   │                  │               │
6 feature packages    │               │
(one per feature)     │               │
   │                  │               │
SharedUI              │               │
(shared views)        │               │
   │                  │               │
   └──────────────────┴───────┬───────┘
                              ▼
                           Domain
             (models, use cases, protocols)
```

- Domain: the rules of the app. It imports no framework beyond Foundation.
- AIKit: the hybrid router and the prompts. It imports Apple's Foundation Models framework and no Firebase.
- FirebaseKit: Firebase AI Logic, App Check, Remote Config, Authentication and Firestore, each behind a Domain protocol.
- AppFlow: the app coordinator, the launch screens and the tab bar. It puts Home, the chat and Settings together. No feature imports another feature, so only AppFlow and the app know more than one.
- OnboardingFeature, FixSentenceFeature, ExplainWordFeature, ChatFeature, HomeFeature and SettingsFeature: one package per feature, with its SwiftUI screens, view models and coordinator. Each imports Domain, DesignSystem and SharedUI only, never another feature.
- SharedUI: the views and texts that more than one feature uses. It imports Domain and DesignSystem only.
- DesignSystem: the "Jody and Pip" design system. Colors, fonts, icons drawn in code and components.
- MVVM with coordinators. View models never navigate. Dependencies come in through initializers. No singletons.
- Swift 6 language mode with strict concurrency, async/await only.
- Written test first with XCTest. Unit tests never touch the network, Firebase or a real model.

## Run it

You need Xcode 27.2 and an iOS 27 simulator or device. The on-device model needs a device with Apple Intelligence turned on, or a simulator on a Mac that has it.

1. Create a Firebase project and add an iOS app with the bundle ID `com.saymode.app`, or change the bundle ID to your own.
2. Download `GoogleService-Info.plist` and put it in `SayMode/`. It is ignored by git.
3. In the Firebase console turn on Firebase AI Logic with the Gemini Developer API, anonymous sign in, Cloud Firestore and App Check.
4. In Remote Config add the key `cloud_model_name` with a Gemini model name and publish it.
5. Deploy the Firestore rules:

```bash
firebase deploy --only firestore:rules --project YOUR_PROJECT_ID
```

6. Open `SayMode.xcodeproj` and run the `SayMode` scheme.
7. On the first run, copy the App Check debug token from the Xcode console and register it in the Firebase console.

Run the tests of one package:

```bash
cd Packages/Domain && xcodebuild test -scheme Domain -destination 'platform=iOS Simulator,name=iPhone Air'
```

The other packages are `AIKit`, `FirebaseKit`, `DesignSystem`, `SharedUI`, `AppFlow` and the 6 feature packages: `OnboardingFeature`, `FixSentenceFeature`, `ExplainWordFeature`, `ChatFeature`, `HomeFeature` and `SettingsFeature`.

To open the app without a Firebase project, for UI work, launch a debug build with the environment variable `SAYMODE_LOCAL_DATA=empty` (starts at onboarding) or `SAYMODE_LOCAL_DATA=home` (starts on Home). Saved data then stays in memory.

## Privacy

- Privacy policy: https://saymode.pages.dev/privacy
- No ads, no tracking and no analytics SDK.
- The chat messages stay in memory and are never saved.

## Credits

- The character art and the logo were made with ChatGPT image generation and edited by the author.
- Fonts: Bricolage Grotesque and Plus Jakarta Sans, both under the SIL Open Font License. The license files are in `Packages/DesignSystem/Sources/DesignSystem/Resources`.
- Firebase Apple SDK, under the Apache License 2.0.

## License

Copyright 2026 Khaled Mohammed.

Licensed under the Apache License, Version 2.0. See [LICENSE](LICENSE).
