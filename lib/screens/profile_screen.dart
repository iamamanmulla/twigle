
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../providers/session_provider.dart';
import '../providers/user_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/subscription_modal.dart';
import '../widgets/edit_profile_sheet.dart';
import '../widgets/glass_toast.dart';
import '../widgets/glass_container.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isBioExpanded = false;

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final user = Provider.of<AuthService>(context).auth.currentUser;
    final email = user?.email ?? 'Guest User';
    final userData = userProvider.userData;

    final username = userData?['username'] as String? ?? 'User';
    final location = userData?['location'] as String?;
    final bio = userData?['bio'] as String?;
    final isPremium = userProvider.isPremium;

    final rawInterests = userData?['interests'];
    List<String> interests = [];
    if (rawInterests is List) {
      interests = List<String>.from(rawInterests);
    } else if (rawInterests is String) {
      interests = [rawInterests];
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            children: [
              const SizedBox(height: 12),
              _buildHeader(context, username, location, isPremium),
              const SizedBox(height: 16),
              if (bio != null && bio.isNotEmpty) ...[
                _buildBio(bio),
                const SizedBox(height: 16),
              ],
              _buildInterests(context, interests, username, location, bio),
              const SizedBox(height: 16),
              _buildAccountCard(email, isPremium),
              const SizedBox(height: 16),
              _buildActions(context, username, interests, location, bio),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    String username,
    String? location,
    bool isPremium,
  ) {
    return _glassCard(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        AppTheme.primaryAccent,
                        AppTheme.sunnyYellow,
                        AppTheme.primaryAccent,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Container(
                    width: 110,
                    height: 110,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                    ),
                    child: Center(
                      child: Text(
                        username.isNotEmpty ? username[0].toUpperCase() : 'U',
                        style: const TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primaryAccent,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 6,
                  right: 6,
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: Colors.greenAccent[400],
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Username Row
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  username,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryText,
                  ),
                ),
                if (isPremium) ...[
                  const SizedBox(width: 8),
                  const Icon(Icons.verified, color: Colors.amber, size: 22),
                ],
              ],
            ),
            const SizedBox(height: 6),
            // Location Row
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.location_on, color: Colors.red[400], size: 16),
                const SizedBox(width: 4),
                Text(
                  location ?? 'Add Location',
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.grey[700],
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            if (!isPremium) ...[
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    showModalBottomSheet(
                      context: context,
                      backgroundColor: Colors.transparent,
                      builder: (_) => const SubscriptionModal(),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryAccent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                  child: const Text('Upgrade to Premium'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBio(String bio) {
    // Show first 3 lines (approx 100 chars? or MaxLines)
    // Actually Text widget has maxLines.
    return _glassCard(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Text(
              bio,
              textAlign: TextAlign.center,
              maxLines: _isBioExpanded ? null : 3,
              overflow: _isBioExpanded
                  ? TextOverflow.visible
                  : TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 15,
                color: AppTheme.primaryText,
                height: 1.4,
              ),
            ),
            if (bio.length > 100) ...[
              // Simple heuristic to show "Read more"
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () => setState(() => _isBioExpanded = !_isBioExpanded),
                child: Text(
                  _isBioExpanded ? 'Read less' : 'Read more',
                  style: const TextStyle(
                    color: AppTheme.primaryAccent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAccountCard(String email, bool isPremium) {
    return _glassCard(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Account Details',
              style: TextStyle(
                fontSize: 13,
                letterSpacing: 0.6,
                fontWeight: FontWeight.w700,
                color: Color(0xFF8A8A8A),
              ),
            ),
            const SizedBox(height: 14),
            _rowItem(
              icon: Icons.email_outlined,
              iconBg: AppTheme.primaryAccent.withValues(alpha: 0.12),
              iconColor: AppTheme.primaryAccent,
              title: 'Email',
              value: email,
            ),
            const SizedBox(height: 12),
            _rowItem(
              icon: Icons.workspace_premium_outlined,
              iconBg: AppTheme.sunnyYellow.withValues(alpha: 0.25),
              iconColor: AppTheme.primaryAccent,
              title: 'Plan',
              value: isPremium ? 'Premium Member' : 'Free Tier',
              trailing: isPremium
                  ? Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppTheme.primaryAccent, Color(0xFFD45A2C)],
                        ),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Text(
                        'Premium',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInterests(
    BuildContext context,
    List<String> interests,
    String username,
    String? location,
    String? bio,
  ) {
    // More vibrant colors for interests
    final bgColors = [
      const Color(0xFFFF9B9B).withValues(alpha: 0.25), // Soft coral
      const Color(0xFFFFD93D).withValues(alpha: 0.3), // Sunny yellow
      const Color(0xFFA8E6CF).withValues(alpha: 0.4), // Mint green
      const Color(0xFFB19CD9).withValues(alpha: 0.25), // Lavender
      const Color(0xFF95D5FF).withValues(alpha: 0.3), // Sky blue
      const Color(0xFFFFB6C1).withValues(alpha: 0.3), // Pink
    ];
    final textColors = [
      const Color(0xFFD63447), // Coral
      const Color(0xFFCC8B00), // Gold
      const Color(0xFF2D6A4F), // Green
      const Color(0xFF7209B7), // Purple
      const Color(0xFF1E88E5), // Blue
      const Color(0xFFE91E63), // Pink
    ];

    return _glassCard(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'My Interests',
                  style: TextStyle(
                    fontSize: 18,
                    letterSpacing: 0.3,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryText,
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: AppTheme.primaryAccent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: IconButton(
                    onPressed: () => _openEditProfile(
                      context,
                      username,
                      interests,
                      location,
                      bio,
                    ),
                    icon: const Icon(
                      Icons.edit_outlined,
                      size: 20,
                      color: AppTheme.primaryAccent,
                    ),
                    padding: const EdgeInsets.all(8),
                    constraints: const BoxConstraints(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            interests.isEmpty
                ? Column(
                    children: [
                      const SizedBox(height: 12),
                      Text(
                        "Add your interests to find your vibe!",
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () => _openEditProfile(
                          context,
                          username,
                          interests,
                          location,
                          bio,
                        ),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Add Interests'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryAccent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  )
                : Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      ...List.generate(interests.length, (index) {
                        final colorIndex = index % bgColors.length;
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: bgColors[colorIndex],
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: textColors[colorIndex].withValues(
                                alpha: 0.2,
                              ),
                              width: 1.5,
                            ),
                          ),
                          child: Text(
                            interests[index],
                            style: TextStyle(
                              color: textColors[colorIndex],
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                        );
                      }),
                      // Add More Button
                      GestureDetector(
                        onTap: () => _openEditProfile(
                          context,
                          username,
                          interests,
                          location,
                          bio,
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AppTheme.primaryAccent,
                              width: 2,
                            ),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.add_circle_outline,
                                color: AppTheme.primaryAccent,
                                size: 18,
                              ),
                              SizedBox(width: 6),
                              Text(
                                'Add more',
                                style: TextStyle(
                                  color: AppTheme.primaryAccent,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildActions(
    BuildContext context,
    String username,
    List<String> interests,
    String? location,
    String? bio,
  ) {
    return _glassCard(
      child: Column(
        children: [
          _actionRow(
            label: 'Edit profile',
            icon: Icons.edit_outlined,
            iconBg: AppTheme.primaryAccent.withValues(alpha: 0.12),
            iconColor: AppTheme.primaryAccent,
            onTap: () =>
                _openEditProfile(context, username, interests, location, bio),
          ),
          const Divider(height: 1, color: Color(0xFFE8E8E8)),
          _actionRow(
            label: 'Settings',
            icon: Icons.settings_outlined,
            iconBg: const Color(0xFF6B7280).withValues(alpha: 0.15),
            iconColor: const Color(0xFF6B7280),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
          ),
          const Divider(height: 1, color: Color(0xFFE8E8E8)),
          _actionRow(
            label: 'Share profile',
            icon: Icons.share_outlined,
            iconBg: AppTheme.sunnyYellow.withValues(alpha: 0.2),
            iconColor: AppTheme.primaryAccent,
            onTap: () {
              showGlassToast(context, 'Share link copied!');
            },
          ),
          const Divider(height: 1, color: Color(0xFFE8E8E8)),
          _actionRow(
            label: 'Logout',
            icon: Icons.logout,
            iconBg: const Color(0xFFEF4444).withValues(alpha: 0.15),
            iconColor: const Color(0xFFEF4444),
            onTap: () {
              Provider.of<AuthService>(context, listen: false).signOut();
              Provider.of<SessionProvider>(
                context,
                listen: false,
              ).stopSession();
            },
            danger: true,
          ),
        ],
      ),
    );
  }

  // Logic Helper
  Future<void> _openEditProfile(
    BuildContext context,
    String username,
    List<String> currentInterests,
    String? currentLocation,
    String? currentBio,
  ) async {
    final result = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => EditProfileSheet(
        currentUsername: username,
        currentInterests: currentInterests,
        currentLocation: currentLocation,
        currentBio: currentBio,
      ),
    );

    if (result != null && result is Map) {
      // Update Provider/Firestore
      if (context.mounted) {
        await Provider.of<UserProvider>(context, listen: false).updateProfile(
          username: result['username'],
          interests: result['interests'],
          location: result['location'],
          bio: result['bio'],
        );
        showGlassToast(context, 'Profile updated successfully!');
      }
    }
  }

  Widget _glassCard({required Widget child}) {
    return GlassContainer(
      width: double.infinity,
      padding: EdgeInsets.zero, // _glassCard had no padding internally
      color: Colors.white.withValues(alpha: 0.8),
      borderRadius: BorderRadius.circular(28),
      child: child,
    );
  }

  Widget _rowItem({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String value,
    Widget? trailing,
  }) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
          child: Icon(icon, color: iconColor, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[700],
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primaryText,
                ),
              ),
            ],
          ),
        ),
        if (trailing != null) trailing,
      ],
    );
  }

  Widget _actionRow({
    required String label,
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required VoidCallback onTap,
    bool danger = false,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: danger
                      ? const Color(0xFFEF4444)
                      : AppTheme.primaryText,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: danger ? const Color(0xFFEF4444) : Colors.grey[600],
            ),
          ],
        ),
      ),
    );
  }
}
