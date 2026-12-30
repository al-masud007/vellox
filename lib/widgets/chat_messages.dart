import 'package:vellox/widgets/vellox_style.dart';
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
          return const Center(child: CircularProgressIndicator(color: mint));
        }
        if (!messagessnapshot.hasData || messagessnapshot.data!.docs.isEmpty) {
          return const Center(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  VelloxMark(),
                  SizedBox(height: 16),
                  Text(
                    'Start the conversation',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Say hello to the group.',
                    style: TextStyle(color: muted),
                  ),
                ],
              ),
            ),
          );
        }

        if (messagessnapshot.hasError) {
          return Center(
            child: Text(
              'Error: ${messagessnapshot.error}',
              style: const TextStyle(color: muted),
            ),
          );
        }

        final chatDocs = messagessnapshot.data!.docs;
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 6),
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
            final messageText = chatMessage['text'];

            if (nextUserIsSame) {
              return MessageBubble.next(message: messageText, isMe: isMe);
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
