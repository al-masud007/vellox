# Vellox

A Flutter chat application using Firebase Authentication, Cloud Firestore, Firebase Cloud Messaging, and Cloudinary for user profile images.

## What's Implemented

- **Auth State Routing (`lib/main.dart`, `lib/Screens/splash.dart`):** Listens to `FirebaseAuth.instance.authStateChanges()` and switches between `SplashScreen`, `AuthScreen`, and `ChatScreen`.
- **Login & Sign Up (`lib/Screens/auth.dart`):**
  - Toggle between Login and Sign Up modes with form validation for email, username (minimum 4 characters on sign up), and password (minimum 6 characters).
  - Authenticates users with Firebase Auth (`signInWithEmailAndPassword` / `createUserWithEmailAndPassword`) and shows error messages via `SnackBar` (including duplicate email handling).
  - Displays a loading spinner during authentication and upload requests.
- **Profile Image Picker & Upload (`lib/widgets/user_image_picker.dart`, `lib/Screens/auth.dart`):**
  - Captures and previews a user avatar using `image_picker` (camera input, `CircleAvatar` preview, option to change image).
  - Uploads the image to Cloudinary via `http.MultipartRequest` using an unsigned upload preset.
  - Saves `username`, `email`, and `image_url` to Cloud Firestore under `users/{uid}`.
- **Chat Screen, Logout & Push Notifications (`lib/Screens/chat.dart`):**
  - Displays the message list and input bar, with a logout button in the app bar calling `FirebaseAuth.instance.signOut()`.
  - Requests notification permissions via `FirebaseMessaging` on startup and subscribes the device to the `chat` topic.
- **Sending, Streaming & Message Bubbles (`lib/widgets/new_messages.dart`, `lib/widgets/chat_messages.dart`, `lib/widgets/message_bubble.dart`):**
  - Sends messages (`text`, `createdAt`, `userId`, `username`, `image_url`) to the `messages` collection in Cloud Firestore using the signed-in user's profile from `users/{uid}`.
  - Streams messages from Firestore ordered by `createdAt` (descending) in a reversed `ListView.builder` with loading, empty, and error states.
  - Groups consecutive messages from the same sender and renders styled bubbles (`MessageBubble.first` / `MessageBubble.next`) with sender alignment, usernames, and user avatars.

## Tech Stack

- Flutter & Dart (`^3.10.7`)
- `firebase_core` (`^5.1.0`)
- `firebase_auth` (`^7.0.1`)
- `cloud_firestore` (`^7.1.0`)
- `firebase_messaging` (`^17.0.1`)
- `image_picker` (`^1.2.3`)
- `http` (`^1.7.0`)

## Project Structure

```text
vellox/
├── android/
├── assets/
│   └── images/
│       └── chat.png
├── ios/
├── lib/
│   ├── Screens/
│   │   ├── auth.dart
│   │   ├── chat.dart
│   │   └── splash.dart
│   ├── widgets/
│   │   ├── chat_messages.dart
│   │   ├── message_bubble.dart
│   │   ├── new_messages.dart
│   │   └── user_image_picker.dart
│   ├── firebase_options.dart
│   └── main.dart
├── test/
│   └── widget_test.dart
├── firebase.json
└── pubspec.yaml
```

## Getting Started

1. Clone the repo and install packages:
   ```bash
   git clone https://github.com/al-masud007/vellox.git
   cd vellox
   flutter pub get
   ```
2. Set up Firebase for your own project if needed (`flutterfire configure`) and enable **Email/Password Authentication** and **Cloud Firestore** in the Firebase Console.
   *(Currently `lib/firebase_options.dart` is configured for Android and iOS.)*
3. Update the Cloudinary `cloudName` and `uploadPreset` (unsigned preset) in `lib/Screens/auth.dart` if using your own Cloudinary account.
4. Run the app:
   ```bash
   flutter run
   ```

## Upcoming

- Triggering push notifications to the `chat` topic when new messages are sent
- Updating widget tests in `test/widget_test.dart`
