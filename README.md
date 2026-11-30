# saymode

saymode is a hybrid AI language tutor for iPhone. Jody, the tutor, fixes your sentences, explains new words and chats with you about your day.

Quick answers run on the iPhone with Apple's on-device model. When that model can't answer, Gemini answers in the cloud through Firebase AI Logic. Every answer shows a small badge that says who wrote it: On device or Cloud.

Built for the Firebase #BuildHybridAI 2026 hackathon, iOS track.

<p>
  <img src="docs/screenshots/home.png" width="160" alt="Home with today's chat, Fix my sentence and Explain a word">
  <img src="docs/screenshots/chat.png" width="160" alt="The chat with a Jody fixed it card and the On device badge">
  <img src="docs/screenshots/fix-my-sentence.png" width="160" alt="Fix my sentence with the fix, the reason and the On device badge">
  <img src="docs/screenshots/explain-a-word.png" width="160" alt="Explain a word with the meaning, the pronunciation and an example">
  <img src="docs/screenshots/cloud-permission.png" width="160" alt="The app asks before it sends text to the cloud model">
</p>

## Try it

- TestFlight public link: https://testflight.apple.com/join/Ps1C1us8
- Demo video (2 minutes): https://youtu.be/kRrU5hSfsls
- Needs an iPhone on iOS 27. There is no account and no sign up.
- On an iPhone with Apple Intelligence, quick answers come from the on-device model and show the On device badge. On other iPhones the app asks once, then Gemini answers in the cloud and the badge says Cloud. The video shows the on-device path, recorded in the iOS 27.2 Simulator on a Mac with Apple Intelligence.

## Why it matters

People who learn a language need many small corrections every day, and they need them fast and in private.

- Fast and private first. When the on-device model answers, a fix or a word explanation is written on the iPhone and the text never leaves it. That answer needs no connection, but opening the app does.
- A cloud fallback. When the on-device model is missing, does not support both of your languages, refuses, fails, gives no usable answer, or takes more than 30 seconds, the same request goes to Gemini, once you allow the cloud.
- Honest about it. The app asks before any text goes to the cloud model, and after a yes it does not ask again. A badge shows who wrote the answer.

## What it does

- Onboarding: an optional name, the language you learn, your own language, your level and your goals. English, Spanish, French and German.
- Fix my sentence: write a sentence, get the fix and the reason in your own language.
- Explain a word: get the meaning, an example and the written pronunciation.
- Chat with Jody: Jody starts the chat, replies like a friend, and fixes your mistakes in a "Jody fixed it" card.
- The chat follows your level. For a beginner Jody writes in your own language and adds a short phrase to try. For an intermediate learner she writes in the language you learn, with the translation under it. For an advanced learner she writes in the language you learn only.
- When you write in your own language, the fix card shows the sentence in the language you learn.
- A speaker button under each of Jody's messages reads the whole message aloud, each part with a voice of its own language, so you hear how to say it.
- Progress on Home: when you close a chat with at least 3 messages from you, the AI writes a short summary in your own language. Home shows the latest one with its date and badge.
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
            │                 user allowed the cloud? ── no ──► ask first
            │                              │ yes
            │                 GeminiLanguageModel (Firebase AI Logic)
            │                 through LanguageModelSession
            ▼                              ▼
       badge: On device               badge: Cloud
```

- Both models run through Apple's `LanguageModelSession`, so one code path asks for a typed `@Generable` answer from either one.
- The cloud model comes from `FirebaseAI.firebaseAI(backend: .googleAI(), useLimitedUseAppCheckTokens: true).geminiLanguageModel(name:)`.
- Where it is in the code: Firebase AI Logic is imported and called in `Packages/FirebaseKit/Sources/FirebaseKit/CloudModel.swift`. The router is `Packages/AIKit/Sources/AIKit/HybridGenerator.swift`. Each request runs in `Packages/AIKit/Sources/AIKit/GenerationEngine.swift`. The app connects them in `SayMode/CompositionRoot.swift`.
- The model name is read from Remote Config (`cloud_model_name`) on every cloud request. The app holds no model name.
- App Check protects every cloud call, with replay protection. No AI key ships in the app.
- The app asks before the first cloud answer and saves only a yes. After a no it asks again next time. A progress summary never asks, so without a yes the cloud does not write it.
- The router sets the badge, never the model, so the badge cannot be wrong.
- The on-device model gets an answer length cap and a time limit. A busy cloud model is retried.
- The sentence, the word and the chat messages always go in the prompt and the rules in the instructions, so that text cannot rewrite the rules. The optional name, 30 characters at most, is the only typed text in the instructions.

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
   ┌──────────────────┼───────────────┬───────────────┬──────────────┐
AppFlow             AIKit          FirebaseKit     SpeechKit      DesignSystem
(coordinator,    (hybrid router)  (Firebase SDK)  (Jody's voice)  (tokens, components)
 tab bar)             │               │               │
   │                  │               │               │
6 feature packages    │               │               │
(one per feature)     │               │               │
   │                  │               │               │
SharedUI              │               │               │
(shared views)        │               │               │
   │                  │               │               │
   └──────────────────┴───────┬───────┴───────────────┘
                              ▼
                           Domain
             (models, use cases, protocols)
```

- Domain: the rules of the app. It imports no framework beyond Foundation.
- AIKit: the hybrid router and the prompts. It imports Apple's Foundation Models framework and no Firebase.
- FirebaseKit: the only package that imports Firebase. Firestore and the user's hidden account sit behind Domain protocols (`LearnerPlanStoring`, `ProgressStoring`, `UserAccount`). Gemini comes out of Firebase AI Logic as Apple's `LanguageModel`, and the app hands it to AIKit. FirebaseKit also starts App Check, reads the model name from Remote Config and signs the user in silently.
- SpeechKit: Jody's voice. The only package that imports Apple's speech synthesizer (`AVSpeechSynthesizer`). It sits behind the Domain protocol `MessageSpeaking`, and the chat reads Jody's messages aloud through it.
- AppFlow: the app coordinator, the launch screens and the tab bar. It puts Home, the chat and Settings together. No feature imports another feature, so only AppFlow and the app know more than one.
- OnboardingFeature, FixSentenceFeature, ExplainWordFeature, ChatFeature, HomeFeature and SettingsFeature: one package per feature, with its SwiftUI screens and view models. Onboarding and Home also hold a coordinator, and the Home coordinator opens the chat, Fix my sentence and Explain a word. Each imports Domain, DesignSystem and SharedUI only, never another feature.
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
4. In Remote Config add the key `cloud_model_name` with a Gemini model name, for example `gemini-4-neon`, and publish it. That model needs the Blaze plan.
5. Deploy the Firestore rules from the repo root with the Firebase CLI:

```bash
firebase deploy --only firestore:rules --project YOUR_PROJECT_ID
```

6. Open `SayMode.xcodeproj` and run the `SayMode` scheme. To run on an iPhone, pick your own team and bundle ID in Signing & Capabilities first.
7. On the first run, copy the App Check debug token from the Xcode console and register it in the Firebase console.

The 13 packages hold 286 unit tests. They use fakes in place of the models, Firebase and the voice. Run the tests of one package:

```bash
cd Packages/Domain && xcodebuild test -scheme Domain -destination 'platform=iOS Simulator,name=iPhone Air'
```

The other packages are `AIKit`, `FirebaseKit`, `SpeechKit`, `DesignSystem`, `SharedUI`, `AppFlow` and the 6 feature packages: `OnboardingFeature`, `FixSentenceFeature`, `ExplainWordFeature`, `ChatFeature`, `HomeFeature` and `SettingsFeature`.

The app also has 8 UI tests in `SayModeUITests`. They run Apple's accessibility audit on the design system components and check that every control is on screen, tappable and at least 44 pt, at the default and the largest text size. They need the `GoogleService-Info.plist` from step 2.

```bash
xcodebuild test -project SayMode.xcodeproj -scheme SayMode -destination 'platform=iOS Simulator,name=iPhone Air'
```

For UI work you can skip the console setup. Launch a debug build with the environment variable `SAYMODE_LOCAL_DATA=empty` (starts at onboarding) or `SAYMODE_LOCAL_DATA=home` (starts on Home). Saved data then stays in memory and never reaches Firestore. The app still needs the `GoogleService-Info.plist` from step 2 to start, and cloud answers still need the full setup.

## Privacy

- Privacy policy: https://saymode.pages.dev/privacy
- No ads, no tracking and no analytics SDK.
- The chat messages stay in memory and are never saved. The progress summary is saved, and it sums up that chat.
- The voice that reads Jody's messages aloud is the iPhone's own. It runs on the iPhone and records nothing.

## Built for this hackathon

saymode is a new project made for this hackathon. There is no code from before the submission period: the repo starts on 26 November 2026, and all code and assets were made after the period opened on 11 November 2026.

## Credits

- The character art, the logo and the app icon were made with ChatGPT image generation and edited by the author.
- Fonts: Bricolage Grotesque and Plus Jakarta Sans, both under the SIL Open Font License. The license files are in `Packages/DesignSystem/Sources/DesignSystem/Resources`.
- Firebase Apple SDK, under the Apache License 2.0.

## License

Copyright 2026 Khaled Mohammed.

Licensed under the Apache License, Version 2.0. See [LICENSE](LICENSE).
