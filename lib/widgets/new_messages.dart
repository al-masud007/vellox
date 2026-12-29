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
    return Padding(
      padding: const EdgeInsets.only(left: 15.0, right: 1.0, bottom: 14.0),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              decoration: const InputDecoration(labelText: 'Send a message...'),
              textCapitalization: TextCapitalization.sentences,
              enableSuggestions: true,
              autocorrect: true,
              controller: _messageController,
            ),
          ),
          IconButton(onPressed: _submitMessage, icon: const Icon(Icons.send)),
        ],
      ),
    );
  }
}
