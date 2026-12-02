# Vellox

A Flutter mobile application built with Firebase Authentication, currently featuring app theming, asset setup, and an email/password authentication flow (Login & Sign Up).

---

## Current Progress & Features Implemented

### 1. Project & Firebase Setup
- **Firebase Initialization:** Initialized Firebase asynchronously in [`lib/main.dart`](lib/main.dart) using `WidgetsFlutterBinding.ensureInitialized()` and `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)`.
- **FlutterFire Configuration:** Configured Firebase via the FlutterFire CLI (`firebase.json` and `lib/firebase_options.dart`) for **Android** and **iOS** (`com.google.gms.google-services` Gradle plugin configured in `android/settings.gradle.kts` and `android/app/build.gradle.kts`).
- **App Theme & Assets:**
  - Configured Material theming with a purple-seeded `ColorScheme.fromSeed` (`Color.fromARGB(255, 63, 17, 177)`).
  - Added the app chat icon asset (`assets/images/chat.png`) and registered `assets/images/` in `pubspec.yaml`.

### 2. Authentication Screen (`lib/Screens/auth.dart`)
- **Login & Sign Up Mode Toggle:** Switch seamlessly between **Login** and **Sign Up** modes using the toggle button inside the authentication card.
- **Form Validation & State Management:**
  - **Email Address:** Validates that the field is non-empty and contains `@` (`TextInputType.emailAddress`, `autocorrect: false`, `textCapitalization: TextCapitalization.none`).
  - **Password:** Validates a minimum length of 6 characters with masked input (`obscureText: true`).
- **Firebase Email & Password Authentication:**
  - Signs in existing users with `FirebaseAuth.instance.signInWithEmailAndPassword(...)`.
  - Registers new users with `FirebaseAuth.instance.createUserWithEmailAndPassword(...)`.
- **Error Handling & Feedback:**
  - Catches `FirebaseAuthException` (including duplicate email registration via `email-already-in-use`) and displays error messages to the user via `ScaffoldMessenger` `SnackBar`.

---

## Tech Stack

| Category | Package / Tool | Version / Details |
| :--- | :--- | :--- |
| **Framework** | Flutter | Dart SDK `^3.10.7` |
| **Firebase Core** | `firebase_core` | `^5.1.0` |
| **Authentication** | `firebase_auth` | `^7.0.1` |
| **Icons** | `cupertino_icons` | `^1.0.8` |
| **Linting** | `flutter_lints` | `^6.0.0` |

---

## Project Structure

```text
vellox/
├── android/                  # Android configuration (Google Services plugin enabled)
├── assets/
│   └── images/
│       └── chat.png          # Chat bubble graphic displayed on the auth screen
├── ios/                      # iOS configuration
├── lib/
│   ├── Screens/
│   │   └── auth.dart         # AuthScreen (Login / Sign Up form, validation, Firebase Auth)
│   ├── firebase_options.dart # Generated FlutterFire options (Android & iOS)
│   └── main.dart             # App entry point, Firebase initialization, theme & root route
├── test/
│   └── widget_test.dart      # Default Flutter widget test template
├── analysis_options.yaml     # Dart analyzer and flutter_lints configuration
├── firebase.json             # FlutterFire CLI platform configuration
└── pubspec.yaml              # Dependencies and asset declarations
```

---

## Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart SDK `^3.10.7`)
- Android Studio / Xcode or an emulator/physical device (Android or iOS)
- Firebase CLI & FlutterFire CLI (only needed if reconfiguring Firebase for your own project or additional platforms)

### Installation & Running

1. **Clone the repository**
   ```bash
   git clone https://github.com/al-masud007/vellox.git
   cd vellox
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

> **Note:** `DefaultFirebaseOptions` in `lib/firebase_options.dart` is currently configured for **Android** and **iOS** only. Running on Web, Windows, macOS, or Linux requires reconfiguring those targets with `flutterfire configure`.

---

## Next Steps / Pending Work
- Listen to `FirebaseAuth.instance.authStateChanges()` in `main.dart` to route authenticated users to a main/chat screen.
- Build the authenticated chat/home screen and sign-out functionality.
- Add loading state feedback during authentication requests and refine `email-already-in-use` messaging.
- Update `test/widget_test.dart` with tests covering `MyApp` and `AuthScreen`.
