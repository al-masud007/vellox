import 'package:flutter/material.dart';

class ChatMessages extends StatefulWidget {
  const ChatMessages({super.key});

  @override
  State<ChatMessages> createState() => _ChatMessagesState();
}

class _ChatMessagesState extends State<ChatMessages> {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'No messages yet!\n when its sent, they will appear here.',
        style: Theme.of(context).textTheme.bodySmall,
      ),
    );
  }
}
