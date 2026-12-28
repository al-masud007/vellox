import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:vellox/widgets/message_bubble.dart';

class ChatMessages extends StatefulWidget {
  const ChatMessages({super.key});

  @override
  State<ChatMessages> createState() => _ChatMessagesState();
}

class _ChatMessagesState extends State<ChatMessages> {
  final authentiCatedUser = FirebaseAuth.instance.currentUser;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: FirebaseFirestore.instance
          .collection('messages')
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, messagessnapshot) {
        if (messagessnapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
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
          padding: EdgeInsets.only(top: 40, left: 13, right: 13),
          reverse: true,
          itemCount: chatDocs.length,
          itemBuilder: (context, index) {
            final chatMessage = chatDocs[index].data();
            final nextChatMessage = index + 1 < chatDocs.length
                ? chatDocs[index + 1].data()
                : null;
            final currentMessageUserId = chatMessage['userId'];
            final nextMessageUserId = nextChatMessage != null
                ? nextChatMessage['userId']
                : null;
            final nextUserIsSame = nextMessageUserId == currentMessageUserId;
            final isMe = authentiCatedUser?.uid == currentMessageUserId;
            final messageText = chatMessage['text'] ?? '';

            if (nextUserIsSame) {
              return MessageBubble.next(
                message: messageText,
                isMe: isMe,
              );
            } else {
              return MessageBubble.first(
                userImage: chatMessage['image_url'],
                username: chatMessage['username'],
                message: messageText,
                isMe: isMe,
              );
            }
          },
        );
      },
    );
  }
}
