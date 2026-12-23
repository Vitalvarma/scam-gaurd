# ScamGuard — Flutter prototype

A dark Flutter prototype for exploring a private, multilingual scam-call screening experience.

## What is implemented in this source bundle

- Premium dark dashboard and bottom navigation.
- Audio file selection using the platform file picker (selection only; no transcription).
- Manual transcript input and a transparent keyword baseline for six warning categories.
- Risk band calculation (low / medium / high) with visible reasons.
- Trusted family contact management persisted locally with SharedPreferences.
- SMS test flow that opens the device messaging composer for the user to review and send.
- Privacy and model-status screens that disclose what is and is not implemented.

Contact names and phone numbers are stored locally using SharedPreferences and are not encrypted by this app.

## Important: current implementation status

This is a **prototype**, not a validated production scam detector. Speech-to-text, a trained scam classifier, durable scan history, continuous folder monitoring, and automatic alerts are not implemented. Audio files are not transcribed or analyzed; users must enter a transcript. The detector uses phrase matching only and can miss scams or flag benign conversations. Never rely on it as the sole basis for a safety or financial decision.

This folder is a source bundle, not a complete Flutter platform project: generated Android Gradle and iOS Xcode scaffolding are intentionally absent. Use the steps below to create that scaffolding. Flutter must be installed and available on your `PATH`.

## Run the prototype on a device

Open PowerShell in the parent directory that contains this `scam_guard_flutter` folder:

```powershell
flutter create --org com.team9a --platforms=android,ios scam_guard
Copy-Item .\scam_guard_flutter\pubspec.yaml, .\scam_guard_flutter\analysis_options.yaml, .\scam_guard_flutter\README.md .\scam_guard\ -Force
Copy-Item .\scam_guard_flutter\lib\* .\scam_guard\lib\ -Recurse -Force
Copy-Item .\scam_guard_flutter\test\* .\scam_guard\test\ -Recurse -Force
Set-Location .\scam_guard
flutter pub get
flutter analyze
flutter test
flutter run
```

The Android and iOS permission files in this bundle are informational snippets, not complete platform files; neither declares permissions. The current prototype uses the system file picker and messaging composer and does not need microphone, speech-recognition, SMS-send, or broad storage permissions. Do not add permissions for features that are not implemented. iOS builds require macOS with Xcode; Android builds require Android Studio/SDK and a configured device or emulator.

## Model integration plan

### Before real-world use

1. Define the supported use case, target users, supported Android/iOS versions, and whether analysis must work fully offline.
2. Implement and evaluate on-device speech recognition for Telugu, Hindi, English, and code-mixed audio. Validate consent, accuracy in noisy conditions, device resource use, and model licensing.
3. Replace or augment phrase matching with a validated classifier. Test class-wise precision/recall, false-positive rates, calibration, dialect coverage, and adversarial examples using consented, representative data.
4. Establish explicit consent, retention, deletion, and privacy policies. Do not store transcripts or recordings in unencrypted preferences; design secure storage and data minimization before adding scan history.
5. Add user-controlled scan history and deletion, then verify data survives restart and is removed when requested.
6. Design platform-specific import and alert flows. Android document access must use user-granted document-picker permissions; iOS cannot monitor arbitrary folders or silently send SMS.
7. Test on physical devices across supported OS versions, including accessibility, localization, low-memory behavior, and offline behavior. Complete a privacy/security review before release.
8. For distribution, configure Android signing and Play policy review. Build/sign iOS on macOS with Xcode and follow App Store review requirements.

### Speech-to-text (ASR)

1. Select a model that explicitly supports Telugu, Hindi, English and code-mixed utterances.
2. Verify model licence, sample rate, quantization support, Android/iOS operators and memory footprint.
3. Export/convert to a mobile runtime format only if the model's licence and runtime support it.
4. Add model assets using a documented asset manifest; do not bundle model weights until their source and licence are verified.
5. Build a platform service that accepts a local audio path and returns transcript, detected language, timestamps and confidence.
6. Evaluate word error rate separately for each language and for phone-quality/noisy audio.

### Scam classifier

Train/evaluate a separate text classifier for the six labels: threats, urgency, OTP/PIN requests, secrecy, payment demands, and KYC/link requests. Use consented role-play data, speaker-independent splits, class-wise precision/recall/F1, false-positive rate, calibration and confusion matrices. Export to ONNX only after validating tokenizer parity and model outputs on-device. Keep the baseline rules as an explainable fallback, not as a claim of AI accuracy.

### Audio pipeline

- Import only files explicitly selected by the user or from a user-granted directory.
- Normalize to the model's required sample rate and channel count.
- Keep processing in app-private storage; delete temporary audio and transcript files after analysis unless the user explicitly chooses to retain them.
- Android folder monitoring should use Storage Access Framework / persisted URI permissions and a WorkManager-based design where feasible. Do not assume a background worker can continuously monitor arbitrary folders.
- iOS does not permit unrestricted background monitoring of arbitrary folders or access to the native Phone app's call recordings. Support manual import/share-sheet flows instead.

### Family SMS

- Android: implement explicit permission rationale and native SMS sending only after reviewing Google Play policy and the project's distribution method. Prefer user-confirmed compose flow for broad compatibility.
- iOS: apps cannot silently send SMS. Use the system message composer and require the user to tap Send.
- Never include call audio or full transcripts in an alert. Send only minimal warning context, with consent.

## Suggested next engineering milestones

1. Confirm minimum Android/iOS versions and test devices.
2. Implement a real ASR model adapter and benchmark Telugu/Hindi/English.
3. Build a consented role-play dataset and train/evaluate the six-label detector.
4. Add persistent local scan history and user-controlled deletion.
5. Implement Android document-tree folder selection and scheduled file discovery.
6. Add native Android SMS and notification integration with permission handling.
7. Implement iOS share-sheet import and SMS composer fallback.
8. Run privacy, security, accessibility and performance tests before demo/release.

## Project structure

```text
lib/
  app.dart
  main.dart
  core/
    models.dart
    theme.dart
  features/
    dashboard/dashboard_screen.dart
    scanner/scanner_screen.dart
    scanner/scam_detector.dart
    contacts/contacts_screen.dart
    history/history_screen.dart
    settings/settings_screen.dart
android/AndroidManifest.permissions.xml
ios/Info.permissions.plist
```
