import 'package:flutter/material.dart';
import 'package:practise_live_chat_flutter_app/data/message.dart';
import 'package:practise_live_chat_flutter_app/data/message_type.dart';
import 'package:practise_live_chat_flutter_app/presentation/widgets/message_item.dart';
import 'package:practise_live_chat_flutter_app/services/firebase_service.dart';

class ChatScreen extends StatefulWidget {
  final Function(bool) onChangeLogin;
  final UserType selectedUserRole;

  const ChatScreen({
    super.key,
    required this.onChangeLogin,
    required this.selectedUserRole,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final FirebaseService _firebaseService = FirebaseService();

  final TextEditingController _messageController = TextEditingController();

  bool isReplying = false;

  bool get _isButtonEnabled {
    return _messageController.text.trim().isNotEmpty;
  }

  @override
  void initState() {
    super.initState();
    _messageController.addListener(() {
      setState(() {}); // Update the UI when the text changes
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  String getSenderType() {
    if (widget.selectedUserRole.messageType.name == 'client') {
      return 'agent';
    } else {
      return 'client';
    }
  }

  String getReceiverId() {
    if (widget.selectedUserRole.messageType.name == 'client') {
      return availableUserTypes
          .where((userType) => userType.messageType == MessageType.agent)
          .first
          .userKey;
    } else {
      return availableUserTypes
          .where((userType) => userType.messageType == MessageType.client)
          .first
          .userKey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        title: Text(
          'Chat with ${getSenderType()}',
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.logout, color: Colors.white),
            onPressed: () {
              widget.onChangeLogin(
                false,
              ); // Call the callback to update login state
            },
          ),
        ],
      ),
      bottomNavigationBar: Padding(
        // This makes the input "float" above the keyboard when it appears
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: Colors.white, // Ensure it has a background
            border: Border(top: BorderSide(color: Colors.grey[300]!)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: TextField(
                  controller: _messageController,
                  maxLines: 5,
                  minLines: 1, // Start small, grow to 5
                  decoration: InputDecoration(
                    hintText: 'Type your message...',
                    filled: true,
                    fillColor: Colors.grey[200],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.0),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: (text) {
                    setState(() {
                      isReplying = true;

                      Future.delayed(Duration(seconds: 2), () {
                        setState(() {
                          isReplying = false;
                        });
                      });
                    });
                    debugPrint('Message input changed: $text');
                  },
                ),
              ),
              const SizedBox(width: 8.0),
              Container(
                width: 50.0,
                height: 50.0,
                decoration: BoxDecoration(
                  color: _isButtonEnabled
                      ? Theme.of(context).primaryColor
                      : Colors.grey[200],
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  padding: EdgeInsets.zero,
                  onPressed: _isButtonEnabled
                      ? () {
                          final data = {
                            'senderId': widget.selectedUserRole.userKey,
                            'receiverId': getReceiverId(),
                            'messageText': _messageController.text.trim(),
                            'messageType':
                                widget.selectedUserRole.messageType.name,
                          };
                          _firebaseService.composeMessage(data);
                          _messageController
                              .clear(); // Clear the input after sending
                        }
                      : null,
                  color: Colors.white,
                  icon: const Icon(Icons.send),
                ),
              ),
            ],
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: StreamBuilder<List<Message>>(
            stream: _firebaseService.getMessageStream(
              widget.selectedUserRole.userKey,
              getReceiverId(),
            ),
            builder: (context, snapshot) {
              // if (snapshot.connectionState == ConnectionState.waiting) {
              //   return const Center(child: CircularProgressIndicator());
              // }

              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }

              // if(snapshot.data!.isEmpty){
              //   return const Center(
              //     child: Text('No messages yet.'),
              //   );
              // }

              final messages = snapshot.data ?? [];

              return ListView.builder(
                reverse: true,
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  final message = messages[index];
                  return MessageItem(
                    isMyMessage:
                        message.messageType ==
                        widget.selectedUserRole.messageType,
                    messageId: message.messageId,
                    messageText: message.messageText,
                    messageType: message.messageType,
                    onDelete: (messageId) {
                      // Implement delete functionality if needed
                      _firebaseService.deleteMessage(messageId);
                    },
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
