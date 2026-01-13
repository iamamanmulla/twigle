import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/auth_buttons.dart';

class MessagesScreen extends StatelessWidget {
  const MessagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.pink[50],
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.chat_bubble_outline,
              size: 60,
              color: AppTheme.primaryAccent,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Random Chat',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryText,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Chat with your contacts one-on-one',
            style: TextStyle(color: Colors.black),
          ),
          const SizedBox(height: 32),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: PrimaryButton(text: 'Start Random Chat', onPressed: () {}),
          ),
        ],
      ),
    );
  }
}
