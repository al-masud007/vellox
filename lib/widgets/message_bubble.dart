import 'package:vellox/widgets/vellox_style.dart';
import 'package:flutter/material.dart';

class MessageBubble extends StatelessWidget {
  const MessageBubble.first({
    super.key,
    required this.userImage,
    required this.username,
    required this.message,
    required this.isMe,
  }) : isFirstInSequence = true;

  const MessageBubble.next({
    super.key,
    required this.message,
    required this.isMe,
  }) : isFirstInSequence = false,
       userImage = null,
       username = null;

  final bool isFirstInSequence;
  final String? userImage;
  final String? username;
  final String message;
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: isFirstInSequence ? 18 : 4),
      child: Row(
        textDirection: isMe ? TextDirection.rtl : TextDirection.ltr,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isFirstInSequence)
            CircleAvatar(
              radius: 18,
              backgroundColor: panel,
              backgroundImage: userImage != null && userImage!.isNotEmpty
                  ? NetworkImage(userImage!)
                  : null,
              child: userImage == null || userImage!.isEmpty
                  ? const Icon(Icons.person, color: lilac)
                  : null,
            )
          else
            const SizedBox(width: 36),
          const SizedBox(width: 9),
          Flexible(
            child: Column(
              crossAxisAlignment: isMe
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                if (username != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: Text(
                      username!,
                      style: TextStyle(
                        color: isMe ? mint : lilac,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                Container(
                  constraints: const BoxConstraints(maxWidth: 420),
                  padding: const EdgeInsets.symmetric(
                    vertical: 11,
                    horizontal: 16,
                  ),
                  decoration: BoxDecoration(
                    color: isMe ? null : const Color(0xff303551),
                    gradient: isMe
                        ? const LinearGradient(
                            colors: [mint, Color(0xff66dce4)],
                          )
                        : null,
                    borderRadius: BorderRadius.circular(20).copyWith(
                      topLeft: !isMe && isFirstInSequence
                          ? const Radius.circular(4)
                          : null,
                      topRight: isMe && isFirstInSequence
                          ? const Radius.circular(4)
                          : null,
                    ),
                  ),
                  child: Text(
                    message,
                    style: TextStyle(
                      color: isMe ? night : Colors.white,
                      fontSize: 16,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 28),
        ],
      ),
    );
  }
}
