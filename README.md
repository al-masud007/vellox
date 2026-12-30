# Vellox

Vellox is a Flutter chat app with one shared room. Sign up with an email address, a password, a username, and a photo taken with your camera. Once you sign in, you can read the conversation and send messages in real time.

Cloud Firestore keeps the conversation in sync. When someone sends several messages in a row, their name and photo appear only once for the group.

## Screenshots

| Log in | Create an account | Empty room | Group chat |
| :---: | :---: | :---: | :---: |
| ![Email and password login](docs/screenshots/login.png) | ![Sign-up form with a profile photo option](docs/screenshots/signup.png) | ![Invitation to start the conversation](docs/screenshots/empty.png) | ![Consecutive messages grouped by sender](docs/screenshots/chat.png) |

Captured on a Pixel 6 Pro emulator running Android 15. The conversation uses local sample messages.

## Run locally

You'll need Flutter with Dart `^3.10.7`, the FlutterFire CLI, and an Android or iOS device with a working camera.

```sh
git clone https://github.com/al-masud007/vellox.git
cd vellox
flutter pub get
```

The repository includes Firebase configuration and points to an existing Cloudinary account and notification API. To use your own services, update all three before sending test messages.

1. In Firebase, enable Email/Password sign-in and create a Cloud Firestore database. Run `flutterfire configure` from the project root and select your project.
2. In Cloudinary, create an unsigned upload preset. Set `cloudName` and `uploadPreset` in [auth.dart](lib/Screens/auth.dart). Sign-up uploads the profile photo before creating the account.
3. Set `_notifyUrl` in [new_messages.dart](lib/widgets/new_messages.dart) to your notification endpoint. The server code lives outside this repository.

```sh
flutter run
```

## Push notifications

When you open the chat and grant notification permission, the app subscribes your device to the Firebase Cloud Messaging topic `chat`. Signing out leaves that subscription active.

Each time you send a message, the app writes it to Firestore and sends a separate JSON request to the [Vercel notification endpoint](https://vellox-notify-api.vercel.app/api/notify).

```json
{
  "senderName": "Sam",
  "messageText": "Anyone free for lunch?",
  "senderId": "firebase-user-id"
}
```

If you host your own endpoint, have it accept a `POST` request and publish a notification to `chat` in the same Firebase project. Include `senderId` in the FCM data payload so the app can skip alerts for your own messages while it's open.

To check delivery, sign in with different accounts on two devices and allow notifications on both. Send a message from one device. Check that it appears in both chats and that the other device shows an alert. Repeat with the receiving app in the background.
