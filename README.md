# mailerx

A new Flutter project.

## Android emulator login

- Use an emulator image with Google Play Services/Play Store so the Google Sign-In UI can open.
- Add the debug signing SHA-1 for `com.example.mailerx` to your Google Cloud/Firebase OAuth credentials. Command: `keytool -list -v -alias androiddebugkey -keystore ~/.android/debug.keystore -storepass android -keypass android`.
- If you manage credentials with Firebase, download the updated `google-services.json` and place it in `android/app/`.
- Build and run with `flutter run -d <emulator_id>`; release builds now include `INTERNET` so API calls work outside debug.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
# mailerx
