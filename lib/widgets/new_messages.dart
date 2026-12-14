import 'package:flutter/material.dart';

class NewMessages extends StatefulWidget {
  const NewMessages({super.key});

  @override
  State<NewMessages> createState() => _NewMessagesState();
}

class _NewMessagesState extends State<NewMessages> {
  final _enteredMessage = TextEditingController();

  void _submitMessage() {
    final message = _enteredMessage.text;
    if (message.trim().isEmpty) {
      return;
    }

    _enteredMessage.clear();
  }

  @override
  void dispose() {
    _enteredMessage.dispose();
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
              controller: _enteredMessage,
            ),
          ),
          IconButton(onPressed: _submitMessage, icon: const Icon(Icons.send)),
        ],
      ),
    );
  }
}
