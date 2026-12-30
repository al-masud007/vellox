import 'package:vellox/widgets/vellox_style.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:vellox/widgets/chat_messages.dart';
import 'package:vellox/widgets/new_messages.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  Future<void> setupNotificationsSettings() async {
    final fcm = FirebaseMessaging.instance;

    final settings = await fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      await fcm.subscribeToTopic('chat');
      debugPrint('FCM: Subscribed to topic "chat"');
    } else {
      debugPrint('FCM: Permission status = ${settings.authorizationStatus}');
    }
  }

  @override
  void initState() {
    super.initState();
    setupNotificationsSettings();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: night,
      appBar: AppBar(
        backgroundColor: night,
        foregroundColor: Colors.white,
        toolbarHeight: 76,
        leadingWidth: 68,
        leading: const Center(child: VelloxMark(size: 42)),
        titleSpacing: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Vellox',
              style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -.6),
            ),
            Text('Group chat', style: TextStyle(color: muted, fontSize: 13)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Log out',
            icon: const Icon(Icons.logout_rounded, color: lilac),
            onPressed: () {
              FirebaseAuth.instance.signOut();
            },
          ),
        ],
      ),
      body: const DecoratedBox(
        decoration: horizon,
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              Expanded(child: ChatMessages()),
              NewMessages(),
            ],
          ),
        ),
      ),
    );
  }
}
