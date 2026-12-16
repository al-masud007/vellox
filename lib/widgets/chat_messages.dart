import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

class ChatMessages extends StatefulWidget {
  const ChatMessages({super.key});

  @override
  State<ChatMessages> createState() => _ChatMessagesState();
}

class _ChatMessagesState extends State<ChatMessages> {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: FirebaseFirestore.instance
          .collection('messages')
          .orderBy('createdAt', descending: false)
          .snapshots(),
      builder: (context, messagessnapshot) {
        if (messagessnapshot.connectionState == ConnectionState.waiting) {
          return CircularProgressIndicator();
        }
        if (!messagessnapshot.hasData || messagessnapshot.data!.docs.isEmpty) {
          return Center(
            child: Text(
              'No messages yet!\n when its sent, they will appear here.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          );
        }

        if (messagessnapshot.hasError) {
          return Center(
            child: Text(
              'Error: ${messagessnapshot.error}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          );
        }

        final chatDocs = messagessnapshot.data!.docs;
        return ListView.builder(
          reverse: true,
          itemCount: chatDocs.length,
          itemBuilder: (context, index) => Container(
            padding: EdgeInsets.symmetric(vertical: 10, horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  chatDocs[index]['username'],
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 4),
                Text(chatDocs[index]['text']),
              ],
            ),
          ),
        );
      },
    );
  }
}
