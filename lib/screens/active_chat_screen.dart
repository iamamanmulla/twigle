import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/chat_service.dart';
import '../theme/app_theme.dart';
import '../providers/user_provider.dart';

class ActiveChatScreen extends StatefulWidget {
  final String chatId;
  final bool isRandomChat;
  final String? roomName;

  const ActiveChatScreen({
    super.key, 
    required this.chatId, 
    this.isRandomChat = false,
    this.roomName,
  });

  @override
  State<ActiveChatScreen> createState() => _ActiveChatScreenState();
}

class _ActiveChatScreenState extends State<ActiveChatScreen> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  void _sendMessage() {
    if (_textController.text.trim().isEmpty) return;
    
    Provider.of<ChatService>(context, listen: false)
        .sendMessage(widget.chatId, _textController.text.trim());
        
    _textController.clear();
  }

  void _handleLeave() async {
    final chatService = Provider.of<ChatService>(context, listen: false);
    
    if (widget.isRandomChat) {
      await chatService.endSession(widget.chatId);
    } else {
      await chatService.leaveRoom(widget.chatId);
    }
    
    if (mounted) Navigator.pop(context);
  }

  void _handleNext() async {
    final chatService = Provider.of<ChatService>(context, listen: false);
    
    // 1. End current session
    await chatService.endSession(widget.chatId);
    
    if (mounted) {
      Navigator.pop(context); // Go back to dashboard
      // 2. Automatically trigger search in dashboard 
      // (This requires passing state back or using a provider to trigger 'auto-search')
      // For simplicity, we just pop back. The user can click start again.
      // To auto-start, we could pass a result `true` to Navigator.pop
    }
  }

  void _reportChat() {
     showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Report'),
        content: const TextField(
          decoration: InputDecoration(hintText: 'Reason for reporting...'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), 
            child: const Text('Cancel')
          ),
          TextButton(
            onPressed: () {
               Provider.of<ChatService>(context, listen: false).reportEntity(
                 reportedId: widget.chatId, 
                 reason: 'User Report', 
                 type: widget.isRandomChat ? 'user_session' : 'room'
               );
               Navigator.pop(context);
               ScaffoldMessenger.of(context).showSnackBar(
                 const SnackBar(content: Text('Report submitted. thank you.'))
               );
            },
            child: const Text('Report', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
     final userProvider = Provider.of<UserProvider>(context); 
     final myUid = userProvider.userData?['uid'];

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.isRandomChat ? 'Random User' : widget.roomName ?? 'Chat Room', 
              style: const TextStyle(fontSize: 18)
            ),
             if (widget.isRandomChat)
              const Text('Private Session', style: TextStyle(fontSize: 12, color: Colors.white70)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.flag_outlined, color: Colors.redAccent),
            onPressed: _reportChat,
          ),
          if (widget.isRandomChat)
            TextButton(
              onPressed: _handleNext,
              child: const Text('Next', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
        ],
      ),
      body: Column(
        children: [
          // Messages List
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: Provider.of<ChatService>(context).getMessages(widget.chatId),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data!.docs;
                
                return ListView.builder(
                  reverse: true, // Show newest at bottom (if we reverse list order)
                  // But usually Firestore newest is at top if descending.
                  // Let's assume standard chat UI: Newest at bottom.
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data = docs[index].data() as Map<String, dynamic>;
                    final isMe = data['senderId'] == myUid;
                    
                    return Align(
                      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isMe ? AppTheme.primaryAccent : Colors.grey[300],
                          borderRadius: BorderRadius.circular(16).copyWith(
                            bottomRight: isMe ? Radius.zero : null,
                            bottomLeft: !isMe ? Radius.zero : null,
                          ),
                        ),
                        child: Text(
                          data['text'] ?? '',
                          style: TextStyle(color: isMe ? Colors.white : Colors.black87),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          
          // Input Area
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _textController,
                    decoration: const InputDecoration(
                      hintText: 'Type a message...',
                      border: InputBorder.none,
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send, color: AppTheme.primaryAccent),
                  onPressed: _sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
