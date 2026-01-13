import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../theme/app_theme.dart';
import '../services/chat_service.dart';
import '../models/group_model.dart';
import 'group_chats_screen.dart';
import '../widgets/glass_container.dart';
import 'active_chat_screen.dart';

class RandomChatDashboard extends StatefulWidget {
  const RandomChatDashboard({super.key});

  @override
  State<RandomChatDashboard> createState() => _RandomChatDashboardState();
}

class _RandomChatDashboardState extends State<RandomChatDashboard> {
  bool _isSearching = false;

  void _toggleSearch() async {
    final chatService = Provider.of<ChatService>(context, listen: false);

    setState(() {
      _isSearching = !_isSearching;
    });

    if (_isSearching) {
      await chatService.joinQueue();
    } else {
      await chatService.leaveQueue();
    }
  }

  @override
  Widget build(BuildContext context) {
    final chatService = Provider.of<ChatService>(context, listen: false);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: StreamBuilder<QuerySnapshot>(
        stream: chatService.getMyActiveSession(),
        builder: (context, snapshot) {
          // Match Found Logic
          if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
            final sessionDoc = snapshot.data!.docs.first;
            final sessionId = sessionDoc.id;

            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (_isSearching) setState(() => _isSearching = false);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      ActiveChatScreen(chatId: sessionId, isRandomChat: true),
                ),
              );
            });
          }

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    children: [
                      const Text('💬', style: TextStyle(fontSize: 24)),
                      const SizedBox(width: 8),
                      const Text(
                        'Chat Connect',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primaryText,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Start meaningful conversations',
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Random Chat Hero Card
                  _buildHeroCard(),

                  const SizedBox(height: 20),

                  // Chat Options Grid (2x2)
                  Row(
                    children: [
                      Expanded(
                        child: _buildChatOptionCard(
                          emoji: '🌍',
                          title: 'By Language',
                          subtitle: 'Chat in your tongue',
                          onlineCount: '456 online',
                          color: const Color(0xFF4A90E2),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildChatOptionCard(
                          emoji: '🎯',
                          title: 'By Topic',
                          subtitle: 'Choose what to discuss',
                          onlineCount: '789 online',
                          color: const Color(0xFFE94B3C),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _buildChatOptionCard(
                          emoji: '⚡',
                          title: 'Speed Chat',
                          subtitle: 'Quick 5-min convos',
                          onlineCount: '234 online',
                          color: const Color(0xFFF5A623),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildChatOptionCard(
                          emoji: '🎭',
                          title: 'Anonymous',
                          subtitle: 'Stay incognito',
                          onlineCount: '567 online',
                          color: const Color(0xFF50E3C2),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Trending Chats Section
                  _buildTrendingChats(context),

                  const SizedBox(height: 20),

                  // Stats Banner
                  _buildStatsBanner(),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeroCard() {
    return GlassContainer(
      padding: const EdgeInsets.all(20),
      borderRadius: BorderRadius.circular(24),
      color: Colors.white.withValues(alpha: 0.85),
      child: Column(
        children: [
          Row(
            children: [
              // Icon
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFB5A7), Color(0xFFFCD5CE)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.chat_bubble,
                  color: Colors.white,
                  size: 30,
                ),
              ),
              const SizedBox(width: 16),

              // Text
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Random Chat',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primaryText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Connect with someone new instantly',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // CTA Button
          GestureDetector(
            onTap: _toggleSearch,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                gradient: _isSearching
                    ? LinearGradient(
                        colors: [Colors.grey.shade400, Colors.grey.shade600],
                      )
                    : const LinearGradient(
                        colors: [Color(0xFFFF6B6B), Color(0xFFFF8E53)],
                      ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color:
                        (_isSearching ? Colors.grey : const Color(0xFFFF6B6B))
                            .withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _isSearching ? 'Stop Searching' : 'Start Chatting Now',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  if (!_isSearching) ...[
                    const SizedBox(width: 6),
                    const Text('🔗', style: TextStyle(fontSize: 16)),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatOptionCard({
    required String emoji,
    required String title,
    required String subtitle,
    required String onlineCount,
    required Color color,
  }) {
    return GestureDetector(
      onTap: _toggleSearch,
      child: GlassContainer(
        padding: const EdgeInsets.all(16),
        borderRadius: BorderRadius.circular(20),
        color: Colors.white.withValues(alpha: 0.8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Emoji Icon
            Text(emoji, style: const TextStyle(fontSize: 48)),
            const SizedBox(height: 12),

            // Title
            Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppTheme.primaryText,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),

            // Subtitle
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),

            // Online Count
            Text(
              onlineCount,
              style: TextStyle(
                fontSize: 13,
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrendingChats(BuildContext context) {
    final chatService = Provider.of<ChatService>(context, listen: false);

    return GlassContainer(
      padding: const EdgeInsets.all(20),
      borderRadius: BorderRadius.circular(20),
      color: Colors.white.withValues(alpha: 0.8),
      child: Column(
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Text('🔥', style: TextStyle(fontSize: 20)),
                  SizedBox(width: 8),
                  Text(
                    'Trending Chats',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.primaryText,
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: () {
                   Navigator.push(
                     context,
                     MaterialPageRoute(builder: (_) => const ChatRoomsScreen()),
                   );
                },
                child: Text(
                  'See all →',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppTheme.primaryAccent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          FutureBuilder<List<GroupModel>>(
            future: chatService.getTrendingGroups(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: Padding(padding: EdgeInsets.all(8), child: CircularProgressIndicator()));
              }
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Text("No trending groups.");
              }

              final groups = snapshot.data!;
              return Column(
                children:
                    groups.map((group) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _buildTrendingChatItem(
                          group.emoji,
                          group.title,
                          '${group.onlineCount} people chatting',
                          group.bgColor,
                        ),
                      );
                    }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTrendingChatItem(
    String emoji,
    String title,
    String subtitle,
    Color bgColor,
  ) {
    return Row(
      children: [
        // Avatar
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
          child: Center(
            child: Text(emoji, style: const TextStyle(fontSize: 24)),
          ),
        ),
        const SizedBox(width: 12),

        // Text
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primaryText,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),

        // Active Indicator
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: Colors.greenAccent[400],
            shape: BoxShape.circle,
          ),
        ),
      ],
    );
  }

  Widget _buildStatsBanner() {
    return GlassContainer(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      borderRadius: BorderRadius.circular(20),
      color: Colors.white.withValues(alpha: 0.8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem('2.4K', 'Active Now', const Color(0xFFFF9500)),
          _buildStatItem('15K', 'Today', const Color(0xFF9B7EDE)),
          _buildStatItem('4.8★', 'Rating', const Color(0xFFFFD93D)),
        ],
      ),
    );
  }

  Widget _buildStatItem(String value, String label, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey[600],
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
