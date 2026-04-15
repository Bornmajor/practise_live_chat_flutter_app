import 'package:practise_live_chat_flutter_app/data/message_type.dart';

class Message {
  final String messageId;
  final String messageText;
  final MessageType messageType;
  final DateTime timestamp;

  Message({
    required this.messageId,
    required this.messageText,
    required this.messageType,
    required this.timestamp,
  });
}
