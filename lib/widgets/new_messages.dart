import 'package:vellox/widgets/vellox_style.dart';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class NewMessages extends StatefulWidget {
  const NewMessages({super.key});

  @override
  State<NewMessages> createState() => _NewMessagesState();
}

class _NewMessagesState extends State<NewMessages> {
  final _messageController = TextEditingController();
  final _notifyUrl = 'https://vellox-notify-api.vercel.app/api/notify';

  void _submitMessage() async {
    final enteredMessage = _messageController.text;
    // Debugging statement to check the entered message
    if (enteredMessage.trim().isEmpty) {
      return;
    }
    final user = FirebaseAuth.instance.currentUser;
    final userData = await FirebaseFirestore.instance
        .collection('users')
        .doc(user!.uid)
        .get();

    FirebaseFirestore.instance.collection('messages').add({
      'text': enteredMessage,
      'createdAt': Timestamp.now(),
      'userId': user.uid,
      'username': userData.data()!['username'],
      'image_url': userData.data()!['image_url'],
    });
    // Inside your _submitMessage() function, right after Firestore .add({...}):

    await http.post(
      Uri.parse(_notifyUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'senderName': userData.data()!['username'],
        'messageText': enteredMessage,
        'senderId': user.uid,
      }),
    );

    _messageController.clear();
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.fromLTRB(20, 6, 6, 6),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              style: const TextStyle(color: Colors.white),
              cursorColor: mint,
              decoration: const InputDecoration(
                hintText: 'Write a message…',
                hintStyle: TextStyle(color: muted),
                border: InputBorder.none,
              ),
              textCapitalization: TextCapitalization.sentences,
              enableSuggestions: true,
              autocorrect: true,
            ),
          ),
          IconButton.filled(
            tooltip: 'Send message',
            style: IconButton.styleFrom(
              backgroundColor: mint,
              foregroundColor: night,
              minimumSize: const Size.square(48),
            ),
            onPressed: _submitMessage,
            icon: const Icon(Icons.send_rounded),
          ),
        ],
      ),
    );
  }
}
