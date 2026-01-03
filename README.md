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

## Backend (Node / Firestore)

MailerX now talks to a Node.js/Express backend that persists the usage
information that used to live in the local SQLite database. That backend
stores the same `LocalUser` structure in Firestore and verifies Firebase ID
tokens before allowing any read/write.

### Key pieces

- **Backend**: `backend/src/index.js` wires up the Express app, middleware, and
  the `/api/v1/users` routes.
- **Firestore structure**: documents live in the `mailerx_users` collection and
  hold `aiUsed`, `translationLimit`, `replyLimit`, `summaryLimit`, `periodStart`,
  etc.
- **Auth guard**: every request requires `Authorization: Bearer <Firebase ID
  token>`; the app already fetches that token via `AuthService.getFirebaseIdToken`.

### Local setup

1. Copy `backend/.env.example` to `backend/.env` and point
   `FIREBASE_SERVICE_ACCOUNT_PATH` at your Firebase service account JSON.
2. Install dependencies from the `backend` folder:
   ```bash
   cd backend
   npm install
   ```
3. Start the server (defaults to port `4000`):
   ```bash
   npm run dev
   ```
   The health check is available at `http://localhost:4000/health`.

### Flutter integration

1. The Flutter app reads `lib/config/backend_config.dart`. The default is
   `http://localhost:4000/api/v1`.
2. If you run on an Android emulator, override the backend URL through
   `dart-define` so the emulator can reach your host machine:
   ```bash
   flutter run --dart-define=MAILERX_BACKEND_URL=http://10.0.2.2:4000/api/v1
   ```
3. For other devices or staging servers, set `MAILERX_BACKEND_URL` to the
   correct host while building or running the app.

The `UserRepository` now POST/GET/PUT to `/api/v1/users` and includes the
Firebase ID token (from `AuthService`) on every request so the new backend can
persist and serve the usage counters that drive the AI limits.
