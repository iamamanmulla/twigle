import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../theme/app_theme.dart';
import '../widgets/auth_buttons.dart';
import '../providers/user_provider.dart';
import '../widgets/subscription_modal.dart';
import '../services/auth_service.dart';
import '../services/chat_service.dart';
import 'active_chat_screen.dart';


class ChatRoomsScreen extends StatefulWidget {
  const ChatRoomsScreen({super.key});

  @override
  State<ChatRoomsScreen> createState() => _ChatRoomsScreenState();
}

class _ChatRoomsScreenState extends State<ChatRoomsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final chatService = Provider.of<ChatService>(context, listen: false);
    final isPremium = userProvider.isPremium;

    return Column(
      children: [
        // Header & Search
        Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Chat Rooms',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppTheme.primaryText),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _searchController,
                onChanged: (val) => setState(() => _searchQuery = val),
                 decoration: InputDecoration(
                  hintText: 'Search rooms...',
                  prefixIcon: const Icon(Icons.search, color: Colors.grey),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ],
          ),
        ),

        // Room List
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: chatService.getRooms(_searchQuery),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                 return const Center(
                  child: Text('No active rooms found. Be the first to create one!'),
                 );
              }

              final rooms = snapshot.data!.docs;

              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: rooms.length,
                itemBuilder: (context, index) {
                  final room = rooms[index].data() as Map<String, dynamic>;
                  final roomId = rooms[index].id;
                  
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),
                      leading: CircleAvatar(
                        backgroundColor: AppTheme.primaryAccent,
                        child: Text(
                          (room['name'] as String)[0].toUpperCase(),
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                      title: Text(room['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(room['description'] ?? 'No description'),
                      trailing: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white, 
                          foregroundColor: AppTheme.primaryAccent,
                          elevation: 0,
                          side: const BorderSide(color: AppTheme.primaryAccent),
                        ),
                        onPressed: () {
                          chatService.joinRoom(roomId);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ActiveChatScreen(chatId: roomId, roomName: room['name']),
                            ),
                          );
                        },
                        child: const Text('Join'),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
        
        // Create Room Fab
        Padding(
           padding: const EdgeInsets.all(16.0),
           child: SizedBox(
             width: double.infinity,
             child: ElevatedButton.icon(
                onPressed: () => _handleCreateRoom(context, isPremium),
                icon: Icon(isPremium ? Icons.add : Icons.lock, color: Colors.white),
                label: const Text('Create New Room', style: TextStyle(color: Colors.white, fontSize: 16)),
                style: ElevatedButton.styleFrom(
                   backgroundColor: AppTheme.primaryAccent,
                   padding: const EdgeInsets.symmetric(vertical: 16),
                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
             ),
           ),
        ),
      ],
    );
  }

  void _handleCreateRoom(BuildContext context, bool isPremium) {
    if (!isPremium) {
      showModalBottomSheet(
        context: context,
        backgroundColor: Colors.transparent,
        builder: (_) => const SubscriptionModal(),
      );
      return;
    }
    
    // Show Create Room Dialog
    showDialog(
      context: context,
      builder: (context) => _CreateRoomDialog(),
    );
  }
}

class _CreateRoomDialog extends StatefulWidget {
  @override
  State<_CreateRoomDialog> createState() => _CreateRoomDialogState();
}

class _CreateRoomDialogState extends State<_CreateRoomDialog> {
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  bool _isLoading = false;

  Future<void> _create() async {
    if (_nameController.text.isEmpty) return;
    
    setState(() => _isLoading = true);
    
    try {
      await Provider.of<ChatService>(context, listen: false).createRoom(
        _nameController.text.trim(), 
        _descController.text.trim(), 
        [] // Tags (to be added later)
      );
      if (mounted) Navigator.pop(context);
    } catch (e) {
       // Handle error (e.g. security rule)
       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Create Room'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Room Name')),
          TextField(controller: _descController, decoration: const InputDecoration(labelText: 'Description')),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(
           onPressed: _isLoading ? null : _create, 
           child: _isLoading ? const CircularProgressIndicator() : const Text('Create'),
        ),
      ],
    );
  }
}
