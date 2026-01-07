import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/auth_buttons.dart';

import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../widgets/subscription_modal.dart';

class VideoCallScreen extends StatelessWidget {
  const VideoCallScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final isPremium = userProvider.isPremium;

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
            child: const Icon(Icons.videocam, size: 60, color: AppTheme.primaryAccent),
          ),
          const SizedBox(height: 24),
          const Text(
            'Video Call',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryText,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Start a video call with your friends and family',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 32),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: PrimaryButton(
              text: 'Start Random Video Call',
              onPressed: () {},
            ),
          ),
           const SizedBox(height: 16),
          // Screen Record Button (Locked)
           Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                   if (isPremium) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Recording Started...')),
                    );
                  } else {
                     showModalBottomSheet(
                      context: context,
                      backgroundColor: Colors.transparent,
                      builder: (_) => const SubscriptionModal(),
                    );
                  }
                },
                icon: Icon(
                  isPremium ? Icons.radio_button_checked : Icons.lock, 
                  size: 20,
                  color: isPremium ? Colors.red : Colors.grey,
                ),
                label: Text(
                  isPremium ? 'Record Screen' : 'Record Screen (Premium)',
                  style: TextStyle(
                     color: isPremium ? Colors.red : Colors.grey,
                  )
                ),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: isPremium ? Colors.red : Colors.grey[300]!),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
