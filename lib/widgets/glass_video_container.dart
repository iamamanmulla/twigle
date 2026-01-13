import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';

class GlassVideoContainer extends StatelessWidget {
  final int uid;
  final String? channelId;
  final RtcEngine engine;
  final bool isRemote;
  final int networkQuality; // 0-6, 0=Unknown, 1=Excellent, 6=Down
  final bool isSpeaking; // Audio Reactive Border

  const GlassVideoContainer({
    super.key,
    required this.uid,
    this.channelId,
    required this.engine,
    this.isRemote = true,
    this.networkQuality = 0,
    this.isSpeaking = false,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      // 1. The Container Shape & Shadow (Matches your CSS .glass-card)
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.25), // Translucent white
        borderRadius: BorderRadius.circular(24), // Rounded corners
        border: Border.all(
          color: isSpeaking
              ? const Color(0xFFFF6B6B) // Coral Pink Glow
              : Colors.white.withValues(alpha: 0.15), // Subtle white border
          width: isSpeaking ? 2.5 : 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: isSpeaking
                ? const Color(0xFFFF6B6B).withValues(
                    alpha: 0.4,
                  ) // Intense pulse
                : const Color(
                    0xFFFFA08E,
                  ).withValues(alpha: 0.15), // Soft Coral shadow
            blurRadius: isSpeaking ? 24 : 32,
            spreadRadius: isSpeaking ? 2 : 0,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      // 2. Clip the video to match the rounded corners
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            // The Video Feed
            AgoraVideoView(
              controller: isRemote
                  ? VideoViewController.remote(
                      rtcEngine: engine,
                      canvas: VideoCanvas(uid: uid),
                      connection: RtcConnection(channelId: channelId),
                    )
                  : VideoViewController(
                      rtcEngine: engine,
                      canvas: const VideoCanvas(uid: 0),
                    ),
            ),

            // 3. Optional: A "Glass" Overlay for Controls (e.g., Mute/Hangup)
            // This sits ON TOP of the video
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: ClipRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(
                    sigmaX: 10.0,
                    sigmaY: 10.0,
                  ), // The Blur
                  child: Container(
                    height: 60,
                    color: Colors.black.withValues(
                      alpha: 0.1,
                    ), // Dark tint for contrast
                    alignment: Alignment.center,
                    child: Text(
                      isRemote
                          ? "Trusted Connection"
                          : "You", // Or your control buttons
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // 4. Network Quality Indicator (Top Right)
            Positioned(top: 12, right: 12, child: _buildNetworkIcon()),
          ],
        ),
      ),
    );
  }

  Widget _buildNetworkIcon() {
    IconData icon;
    Color color;

    // Map Agora Quality 0-6
    // 0: Unknown, 1: Excellent, 2: Good, 3: Poor, 4: Bad, 5: VBad, 6: Down
    switch (networkQuality) {
      case 1: // Excellent
      case 2: // Good
        icon = Icons.signal_cellular_alt;
        color = Colors.greenAccent;
        break;
      case 3: // Poor
        icon = Icons.signal_cellular_alt_2_bar;
        color = Colors.yellowAccent;
        break;
      case 4: // Bad
      case 5: // VBad
      case 6: // Down
        icon = Icons.signal_cellular_connected_no_internet_4_bar;
        color = const Color(0xFFFF6B6B); // Coral Pink
        break;
      default: // Unknown
        return const SizedBox.shrink(); // Hide if unknown
    }

    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.3),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: color, size: 16),
    );
  }
}
