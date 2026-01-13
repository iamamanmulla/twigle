import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/session_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_container.dart';
import '../widgets/animated_background.dart';
import 'video_call_screen.dart';
import 'random_chat_dashboard.dart';
import 'group_chats_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Initialize to 3 (Account) as requested
  int _selectedIndex = 3;

  static const List<Widget> _widgetOptions = <Widget>[
    VideoCallScreen(),
    RandomChatDashboard(),
    ChatRoomsScreen(),
    ProfileScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final session = Provider.of<SessionProvider>(context);

    return Scaffold(
      extendBody: true, // Allow body to extend behind the nav bar
      body: AnimatedBackground(
        child: SafeArea(
          bottom: false,
          child: Stack(
            children: [
              // Main Content
              Column(
                children: [
                  // Optional: Guest Timer Banner (Glass Style)
                  if (session.isGuest)
                    Container(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      padding: const EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 16,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.redAccent.withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Guest Session: ${session.timerText}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                  // Screen Content
                  Expanded(
                    // Add padding at bottom for floating nav
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 100),
                      child: _widgetOptions.elementAt(_selectedIndex),
                    ),
                  ),
                ],
              ),

              // Floating Bottom Navigation
              Positioned(
                bottom: 20,
                left: 20,
                right: 20,
                child: GlassContainer(
                  padding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 8,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildNavItem(0, Icons.videocam, 'Video'),
                      _buildNavItem(1, Icons.chat_bubble, 'Chat'),
                      _buildNavItem(2, Icons.group, 'Groups'),
                      _buildNavItem(3, Icons.person, 'Profile'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isSelected = _selectedIndex == index;

    return GestureDetector(
      onTap: () => _onItemTapped(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: isSelected
            ? BoxDecoration(
                color: AppTheme.sunnyYellow.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(16),
              )
            : null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected
                  ? AppTheme.primaryAccent
                  : AppTheme.secondaryText,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: isSelected
                    ? AppTheme.primaryAccent
                    : AppTheme.secondaryText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
