import 'package:flutter/material.dart';
import '../widgets/glass_container.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F6), // App Theme Background
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: const Row(
                  children: [
                    Icon(Icons.arrow_back, size: 28, color: Color(0xFF2D2D2D)),
                    SizedBox(width: 12),
                    Text(
                      'Settings',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2D2D2D),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // ACCOUNT SECTION
              _buildSectionHeader("ACCOUNT"),
              const SizedBox(height: 8),
              GlassContainer(
                padding: const EdgeInsets.symmetric(vertical: 4),
                borderRadius: BorderRadius.circular(20),
                color: Colors.white.withValues(alpha: 0.6),
                child: Column(
                  children: [
                    _buildSettingsTile(
                      icon: Icons.person_outline,
                      color: const Color(0xFFFFCCBC), // Pastel Orange
                      iconColor: const Color(0xFFE64A19),
                      title: "Account Details",
                      onTap: () {
                        // Navigation placeholder
                      },
                    ),
                    _buildDivider(),
                    _buildSettingsTile(
                      icon: Icons.settings_outlined,
                      color: const Color(0xFFFFE0B2), // Pastel Peach
                      iconColor: const Color(0xFFF57C00),
                      title: "Account Management",
                      onTap: () {
                        // Navigation placeholder
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // GENERAL SECTION
              _buildSectionHeader("GENERAL"),
              const SizedBox(height: 8),
              GlassContainer(
                padding: const EdgeInsets.symmetric(vertical: 4),
                borderRadius: BorderRadius.circular(20),
                color: Colors.white.withValues(alpha: 0.6),
                child: Column(
                  children: [
                    _buildSettingsTile(
                      icon: Icons.description_outlined,
                      color: const Color(0xFFBBDEFB), // Pastel Blue
                      iconColor: const Color(0xFF1976D2),
                      title: "Terms and Conditions",
                      onTap: () {},
                    ),
                    _buildDivider(),
                    _buildSettingsTile(
                      icon: Icons.lock_outline,
                      color: const Color(0xFFBBDEFB),
                      iconColor: const Color(0xFF1976D2),
                      title: "Privacy Policy",
                      onTap: () {},
                    ),
                    _buildDivider(),
                    _buildSettingsTile(
                      icon: Icons.share_outlined,
                      color: const Color(0xFFC8E6C9), // Pastel Green
                      iconColor: const Color(0xFF388E3C),
                      title: "Share this App",
                      onTap: () {},
                    ),
                    _buildDivider(),
                    _buildSettingsTile(
                      icon: Icons.star_outline,
                      color: const Color(0xFFFFF9C4), // Pastel Yellow
                      iconColor: const Color(0xFFFBC02D),
                      title: "Rate this App",
                      onTap: () {},
                    ),
                    _buildDivider(),
                    _buildSettingsTile(
                      icon: Icons.info_outline,
                      color: const Color(0xFFF5F5F5), // Light Grey
                      iconColor: const Color(0xFF616161),
                      title: "About",
                      onTap: () {},
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),
              const Center(
                child: Text(
                  "Version 1.0.0",
                  style: TextStyle(color: Colors.grey),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // Helper Widgets
  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 8.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.grey,
          letterSpacing: 1.0,
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return const Divider(height: 1, thickness: 0.5, indent: 60);
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required Color color,
    required Color iconColor,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: iconColor, size: 22),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 16,
          color: AppTheme.primaryText,
        ),
      ),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
    );
  }
}
