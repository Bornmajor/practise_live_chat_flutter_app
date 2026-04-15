import 'package:flutter/material.dart';
import 'package:practise_live_chat_flutter_app/data/message_type.dart';

class MessageItem extends StatelessWidget {
  final String messageId;
  final String messageText;
  final MessageType messageType;
  final Function(String) onDelete;
  final bool isMyMessage;

  const MessageItem({
    super.key,
    required this.messageId,
    required this.messageText,
    required this.messageType,
    required this.onDelete,
    required this.isMyMessage,
  });

  @override
  Widget build(BuildContext context) {
    // debugPrint('Building MessageItem: $messageType');
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: isMyMessage
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12.0,
                vertical: 8.0,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16.0),
                color: isMyMessage ? Colors.green[100] : Colors.blue[100],
              ),
              child: Text(messageText),
            ),
          ],
        ),
      ),
    );
  }
}
