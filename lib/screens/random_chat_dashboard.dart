import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../theme/app_theme.dart';
import '../widgets/auth_buttons.dart';
import '../services/chat_service.dart';
import 'active_chat_screen.dart';

class RandomChatDashboard extends StatefulWidget {
  const RandomChatDashboard({super.key});

  @override
  State<RandomChatDashboard> createState() => _RandomChatDashboardState();
}

class _RandomChatDashboardState extends State<RandomChatDashboard> {
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    // Clean up queue if we were searching but not matched (on re-enter)
    // Though usually we want to keep searching. 
    // Let's rely on the stream listener below to catch matches.
  }

  void _toggleSearch() async {
    final chatService = Provider.of<ChatService>(context, listen: false);

    setState(() {
      _isSearching = !_isSearching;
    });

    if (_isSearching) {
      // START SEARCH
      await chatService.joinQueue();
    } else {
      // STOP SEARCH
      await chatService.leaveQueue();
    }
  }

  @override
  Widget build(BuildContext context) {
    final chatService = Provider.of<ChatService>(context, listen: false);

    return StreamBuilder<QuerySnapshot>(
      stream: chatService.getMyActiveSession(),
      builder: (context, snapshot) {
        
        // LF MATCH: If snapshot has data, we found a match!
        if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
           final sessionDoc = snapshot.data!.docs.first;
           final sessionId = sessionDoc.id;
           
           // Navigate to Chat Screen automatically
           // Use addPostFrameCallback to avoid build collisions
           WidgetsBinding.instance.addPostFrameCallback((_) {
              // We reset searching state because we are now IN a chat
              if (_isSearching) setState(() => _isSearching = false);
              
              Navigator.push(
                context, 
                MaterialPageRoute(
                  builder: (_) => ActiveChatScreen(
                    chatId: sessionId, 
                    isRandomChat: true,
                  )
                )
              );
           });
        }

        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icon
              Stack(
                alignment: Alignment.center,
                children: [
                   Container(
                    padding: const EdgeInsets.all(30),
                    decoration: BoxDecoration(
                      color: _isSearching ? Colors.purple[50] : Colors.pink[50],
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _isSearching ? Icons.search : Icons.chat_bubble_outline, 
                      size: 80, 
                      color: AppTheme.primaryAccent
                    ),
                  ),
                  if (_isSearching)
                    const SizedBox(
                      width: 140,
                      height: 140,
                      child: CircularProgressIndicator(
                        strokeWidth: 2, 
                        color: AppTheme.primaryAccent
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 32),
              
              // Status Text
              Text(
                _isSearching ? 'Finding a partner...' : 'Random Chat',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryText,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                _isSearching 
                  ? 'Please wait while we connect you.'
                  : 'Chat with random people around the world!',
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 48),

              // Action Button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _toggleSearch,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isSearching ? Colors.grey[300] : AppTheme.primaryAccent,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    ),
                    child: Text(
                      _isSearching ? 'Stop Searching' : 'Start Random Chat',
                      style: TextStyle(
                        fontSize: 18, 
                        fontWeight: FontWeight.bold,
                        color: _isSearching ? Colors.black54 : Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
