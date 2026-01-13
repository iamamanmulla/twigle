import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/chat_service.dart';
import '../theme/app_theme.dart';
import '../providers/user_provider.dart';
import '../widgets/glass_container.dart';
import '../widgets/animated_background.dart';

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

  void _sendMessage() {
    if (_textController.text.trim().isEmpty) return;

    Provider.of<ChatService>(
      context,
      listen: false,
    ).sendMessage(widget.chatId, _textController.text.trim());

    _textController.clear();
  }

  void _handleNext() async {
    final chatService = Provider.of<ChatService>(context, listen: false);
    await chatService.endSession(widget.chatId);
    if (mounted) Navigator.pop(context);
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
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Provider.of<ChatService>(context, listen: false).reportEntity(
                reportedId: widget.chatId,
                reason: 'User Report',
                type: widget.isRandomChat ? 'user_session' : 'room',
              );
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Report submitted.')),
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
      extendBodyBehindAppBar: true, // Glass AppBar needs content behind it
      appBar: AppBar(
        flexibleSpace: GlassContainer(
          borderRadius: BorderRadius.zero,
          blur: 10,
          opacity: 0.2,
          padding: EdgeInsets.zero,
          child: Container(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.isRandomChat
                  ? 'Random User'
                  : widget.roomName ?? 'Chat Room',
              style: const TextStyle(fontSize: 18),
            ),
            if (widget.isRandomChat)
              const Text(
                'Private Session',
                style: TextStyle(fontSize: 12, color: AppTheme.primaryText),
              ),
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
              child: const Text(
                'Next',
                style: TextStyle(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
      body: AnimatedBackground(
        child: Column(
          children: [
            const SizedBox(height: 100), // Spacing for AppBar
            // Messages List
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: Provider.of<ChatService>(
                  context,
                ).getMessages(widget.chatId),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final docs = snapshot.data!.docs;

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    // Firestore usually returns newest first? If so, we need reverse if we show bottom up.
                    // Assuming 'getMessages' orders by timestamp DESC.
                    // If we want standard chat (bottom up), we use reverse: true.
                    reverse: true, // Assuming DESC order
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final data = docs[index].data() as Map<String, dynamic>;
                      final isMe = data['senderId'] == myUid;

                      return Align(
                        alignment: isMe
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: GlassContainer(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          padding: const EdgeInsets.all(12),
                          color: isMe
                              ? AppTheme.primary.withValues(alpha: 0.8)
                              : Colors.white.withValues(alpha: 0.4),
                          // Opacity arg defaults to 0.8, but new logic uses color ?? white.withOpacity
                          // Since I pass color, it uses color's alpha.
                          // So, do NOT pass opacity arg (leave default 0.8 unused, as color is not null).
                          borderRadius: BorderRadius.only(
                            topLeft: const Radius.circular(16),
                            topRight: const Radius.circular(16),
                            bottomLeft: isMe
                                ? const Radius.circular(16)
                                : Radius.zero,
                            bottomRight: isMe
                                ? Radius.zero
                                : const Radius.circular(16),
                          ),
                          child: Text(
                            data['text'] ?? '',
                            style: TextStyle(
                              color: isMe ? Colors.white : AppTheme.primaryText,
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),

            // Input Area
            GlassContainer(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
              padding: const EdgeInsets.only(
                left: 16,
                right: 8,
                bottom: 24,
                top: 16,
              ),
              color: Colors.white.withValues(alpha: 0.3),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.5),
                        ),
                      ),
                      child: TextField(
                        controller: _textController,
                        decoration: const InputDecoration(
                          hintText: 'Type a message...',
                          border: InputBorder.none,
                          hintStyle: TextStyle(color: Colors.black54),
                        ),
                        onSubmitted: (_) => _sendMessage(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _sendMessage,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: const BoxDecoration(
                        color: AppTheme.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.send,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
