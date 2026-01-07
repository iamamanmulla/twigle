import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/session_provider.dart';
import '../theme/app_theme.dart';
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
    // If guest timer is running, we might want to show it somewhere.
    // The previous implementation had it in the AppBar.
    // Since we are now using a Scaffold with Body as the main switcher,
    // we can either add an AppBar here or let each screen have its own.
    // The requirement didn't specify an AppBar, but the timer is crucial.
    // Let's add a conditional AppBar if it's a guest to show the timer, or overlay it.
    // For now, I will implement the requested structure (Scaffold + BottomNav).
    
    // We can wrap the body in a column to show the timer banner if needed, 
    // or just rely on the SessionProvider being handle elsewhere.
    // Let's check session status for the timer logic.
    final session = Provider.of<SessionProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F0F2), // Light pinkish-white
      body: SafeArea(
        child: Column(
          children: [
            // Optional: Timer Banner for Guests
            if (session.isGuest)
              Container(
                width: double.infinity,
                color: Colors.redAccent,
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Center(
                  child: Text(
                    'Guest Session: ${session.timerText}',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            Expanded(
              child: _widgetOptions.elementAt(_selectedIndex),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.videocam_outlined),
            activeIcon: Icon(Icons.videocam),
            label: 'Video Call',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_outline),
            activeIcon: Icon(Icons.chat_bubble),
            label: 'Random Chat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.group_outlined),
            activeIcon: Icon(Icons.group),
            label: 'Chat Rooms',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Account',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: const Color(0xFFC2185B), // Dark reddish-pink
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        onTap: _onItemTapped,
        backgroundColor: Colors.white,
        showUnselectedLabels: true,
      ),
    );
  }
}
