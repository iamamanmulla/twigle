import 'package:flutter/material.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'dart:async';

import '../theme/app_theme.dart';
import '../providers/user_provider.dart';
import '../widgets/glass_video_container.dart';
import '../widgets/glass_toast.dart';
import '../widgets/glass_skeleton.dart';
import '../widgets/radar_searching.dart';
import '../services/matchmaking_service.dart';
import '../widgets/glass_container.dart';

// IMPORTANT: Replace with your actual Agora App ID
const String agoraAppId = "eeda9231b86748b8bd335f64c17d4156";

class VideoCallScreen extends StatefulWidget {
  const VideoCallScreen({super.key});

  @override
  State<VideoCallScreen> createState() => _VideoCallScreenState();
}

class _VideoCallScreenState extends State<VideoCallScreen> {
  RtcEngine? _engine;

  // State
  bool _isSearching = false;
  bool _isConnected = false;
  bool _isEngineReady = false;

  String? _currentSessionId;
  int? _remoteUid; // User ID of the remote user
  bool _localUserJoined = false;

  // Network Quality State (0=Unknown, 1-6 Quality)
  int _localQuality = 0;
  int _remoteQuality = 0;

  // Audio Volume State
  final Set<int> _speakingUsers = {}; // Set of UIDs currently speaking

  StreamSubscription? _sessionSubscription;

  @override
  void initState() {
    super.initState();
    // We don't init Agora immediately. We init when we match or start.
    // actually, it's better to init engine early if we want fast startup,
    // but user flow starts with "Searching".
  }

  @override
  void dispose() {
    _cleanupSession();
    super.dispose();
  }

  Future<void> _cleanupSession() async {
    _sessionSubscription?.cancel();
    _sessionSubscription = null;
    _currentSessionId = null;

    if (_engine != null) {
      await _engine!.leaveChannel();
      await _engine!.release();
      _engine = null;
    }

    if (mounted) {
      setState(() {
        _isConnected = false;
        _isEngineReady = false;
        _remoteUid = null;
        _localUserJoined = false;
      });
    }
  }

  // --- Logic ---

  Future<void> _initAgoraAndJoin(String channelId) async {
    // 1. Permissions
    await [Permission.microphone, Permission.camera].request();

    // 2. Create Engine
    _engine = createAgoraRtcEngine();
    await _engine!.initialize(
      const RtcEngineContext(
        appId: agoraAppId,
        channelProfile: ChannelProfileType.channelProfileCommunication,
      ),
    );

    // 3. Handlers
    _engine!.registerEventHandler(
      RtcEngineEventHandler(
        onJoinChannelSuccess: (RtcConnection connection, int elapsed) {
          debugPrint("local user ${connection.localUid} joined");
          if (mounted) setState(() => _localUserJoined = true);
        },
        onUserJoined: (RtcConnection connection, int remoteUid, int elapsed) {
          debugPrint("remote user $remoteUid joined");
          if (mounted) {
            setState(() {
              _remoteUid = remoteUid;
              // Once remote joins, we are fully connected visually
              _isSearching = false;
            });
          }
        },
        onUserOffline:
            (
              RtcConnection connection,
              int remoteUid,
              UserOfflineReasonType reason,
            ) {
              debugPrint("remote user $remoteUid left channel");
              if (mounted) {
                setState(() => _remoteUid = null);
                // Auto-Next Logic
                showGlassToast(
                  context,
                  'Stranger disconnected. Searching next...',
                  isError: true,
                );
                _handleAutoNext();
              }
            },
        onNetworkQuality:
            (
              RtcConnection connection,
              int remoteUid,
              QualityType txQuality,
              QualityType rxQuality,
            ) {
              // 0 = local user, >0 = remote user
              if (remoteUid == 0) {
                // Use the worse of tx/rx for local indication
                int maxQ = (txQuality.index > rxQuality.index)
                    ? txQuality.index
                    : rxQuality.index;
                if (mounted) setState(() => _localQuality = maxQ);
              } else if (remoteUid == _remoteUid) {
                int maxQ = (txQuality.index > rxQuality.index)
                    ? txQuality.index
                    : rxQuality.index;
                if (mounted) setState(() => _remoteQuality = maxQ);
              }
            },
        onAudioVolumeIndication:
            (
              RtcConnection connection,
              List<AudioVolumeInfo> speakers,
              int totalVolume,
              int vad,
            ) {
              Set<int> currentSpeakers = {};
              for (var speaker in speakers) {
                // 0 is local, others are remote
                // Threshold 5-10 implies speaking
                if ((speaker.volume ?? 0) > 10) {
                  currentSpeakers.add(speaker.uid == 0 ? 0 : speaker.uid!);
                }
              }
              if (mounted) {
                setState(() => _speakingUsers.addAll(currentSpeakers));
              }

              // Logic to remove silent users?
              // Actually, the callback usually returns active speakers.
              // We might need to clear and set.
              if (mounted) {
                setState(() {
                  _speakingUsers.clear();
                  _speakingUsers.addAll(currentSpeakers);
                });
              }
            },
      ),
    );

    // 4. Enable Video
    await _engine!.enableVideo();
    // Enable volume indication: interval 200ms, smooth 3
    await _engine!.enableAudioVolumeIndication(
      interval: 200,
      smooth: 3,
      reportVad: true,
    );
    await _engine!.startPreview();

    // 5. Join Channel
    // Using 0 asks Agora to assign a UID, or we can use our own INT hash if we want.
    // For random chat, 0 is fine as long as we know there's only 1 other person.
    await _engine!.joinChannel(
      token: "", // Temp token or null for testing
      channelId: channelId,
      uid: 0,
      options: const ChannelMediaOptions(
        clientRoleType: ClientRoleType.clientRoleBroadcaster,
        publishCameraTrack: true,
        publishMicrophoneTrack: true,
        autoSubscribeVideo: true,
        autoSubscribeAudio: true,
      ),
    );

    if (mounted) setState(() => _isEngineReady = true);
  }

  // Interest State
  String? _selectedInterest;

  void _startRandomVideo() async {
    setState(() => _isSearching = true);

    final matchmakingService = Provider.of<MatchmakingService>(
      context,
      listen: false,
    );

    // 1. Join Queue (or find match immediately)
    // We don't await the result ID because we listen to the stream anyway for robustness
    await matchmakingService.findPeer(targetInterest: _selectedInterest);

    // 2. Listen for Match
    _sessionSubscription?.cancel();
    _sessionSubscription = matchmakingService.getMyActiveSession().listen((
      snapshot,
    ) async {
      if (snapshot.docs.isNotEmpty && _currentSessionId == null) {
        // MATCH FOUND
        final doc = snapshot.docs.first;
        final sessionId = doc.id;

        _currentSessionId = sessionId;

        setState(() {
          _isConnected = true;
          // _isSearching stays true until we actually see the video/join?
          // Or we can say "Connecting..."
        });

        // 3. Connect via Agora
        await _initAgoraAndJoin(sessionId);
      }
    });
  }

  void _handleManualStop() async {
    final matchmakingService = Provider.of<MatchmakingService>(
      context,
      listen: false,
    );

    if (_isSearching && !_isConnected) {
      await matchmakingService.leaveQueue();
    }

    if (_currentSessionId != null) {
      await matchmakingService.endSession(_currentSessionId!);
    }

    await _cleanupSession();
    if (mounted) setState(() => _isSearching = false);
  }

  void _handleAutoNext() async {
    await _cleanupSession();
    // Re-trigger search
    _startRandomVideo();
  }

  bool _isMuted = false;

  void _onToggleMute() {
    setState(() {
      _isMuted = !_isMuted;
    });
    _engine?.updateChannelMediaOptions(
      ChannelMediaOptions(publishMicrophoneTrack: !_isMuted),
    );
  }

  void _handleSkip() async {
    final matchmakingService = Provider.of<MatchmakingService>(
      context,
      listen: false,
    );
    if (_currentSessionId != null) {
      await matchmakingService.endSession(_currentSessionId!);
    }
    _handleAutoNext();
  }

  Widget _buildMuteButton() {
    return GestureDetector(
      onTap: _onToggleMute,
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          // Logic: If muted, show Coral Pink (Alert). If unmuted, show Glassy White.
          color: _isMuted
              ? const Color(0xFFFF6B6B) // Coral Pink when Muted
              : Colors.white.withValues(alpha: 0.25), // Glassy when Active
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.3),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: _isMuted
                  ? const Color(0xFFFF6B6B).withValues(alpha: 0.4)
                  : Colors.black.withValues(alpha: 0.1),
              blurRadius: 15,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Icon(
          _isMuted ? Icons.mic_off : Icons.mic,
          color: _isMuted
              ? Colors.white
              : const Color(0xFF004E64), // White or Deep Teal
          size: 28,
        ),
      ),
    );
  }

  // --- UI ---

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final isPremium = userProvider.isPremium;
    final isIdle = !_isSearching && !_isConnected;

    if (isIdle) {
      return _buildIdleView(isPremium);
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // 1. Remote Video (Full Screen with Glass Card)
          if (_isEngineReady && _remoteUid != null && _currentSessionId != null)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0), // Add breathing room
                child: AspectRatio(
                  aspectRatio: 9 / 16, // Typical mobile phone ratio
                  child: GlassVideoContainer(
                    uid: _remoteUid!,
                    channelId: _currentSessionId,
                    engine: _engine!,
                    isRemote: true,
                    networkQuality: _remoteQuality,
                    isSpeaking: _speakingUsers.contains(_remoteUid),
                  ),
                ),
              ),
            )
          else
            // Show Searching Radar OR Loading Skeleton
            Center(
              child: _isSearching
                  ? const RadarSearching(
                      centerChild: CircleAvatar(
                        radius: 50,
                        backgroundColor: Colors.white10,
                        child: Icon(
                          Icons.person,
                          size: 50,
                          color: Colors.white,
                        ),
                      ),
                    )
                  : const Padding(
                      padding: EdgeInsets.all(20.0),
                      child: AspectRatio(
                        aspectRatio: 9 / 16,
                        child: GlassSkeleton(borderRadius: 24),
                      ),
                    ),
            ),

          // 2. Local Video (PIP with Glass Card)
          if (_isEngineReady && _localUserJoined)
            Positioned(
              right: 20,
              top: 60,
              child: SizedBox(
                width: 100,
                height: 150,
                child: GlassVideoContainer(
                  uid: 0,
                  engine: _engine!,
                  isRemote: false,
                  networkQuality: _localQuality,
                  isSpeaking: _speakingUsers.contains(0),
                ),
              ),
            ),

          // 4. Controls
          Positioned(
            bottom: 120, // Above nav bar
            left: 0,
            right: 0,
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Mute Button
                  _buildMuteButton(),
                  const SizedBox(width: 30),
                  // Stop Button
                  FloatingActionButton(
                    heroTag: 'stop_video',
                    onPressed: _handleManualStop,
                    backgroundColor: Colors.red,
                    child: const Icon(Icons.call_end, color: Colors.white),
                  ),
                  const SizedBox(width: 30),
                  // Next Button (Skip)
                  if (_isConnected)
                    FloatingActionButton.extended(
                      heroTag: 'next_video',
                      onPressed: _handleSkip,
                      backgroundColor: Colors.white,
                      label: const Text(
                        'Next',
                        style: TextStyle(color: Colors.black),
                      ),
                      icon: const Icon(Icons.skip_next, color: Colors.black),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIdleView(bool isPremium) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20),

            // Header
            const Text(
              'Ready to Connect?',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w800,
                color: AppTheme.primaryText,
                letterSpacing: -0.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Tap a card to start your video adventure',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),

            // Call Option Cards - 2x2 Grid
            Row(
              children: [
                Expanded(
                  child: _buildCallCard(
                    title: 'Random Match',
                    subtitle: 'Surprise me!',
                    onlineCount: '567 online',
                    icon: Icons.videocam,
                    iconColor: Colors.white,
                    iconBgColor: const Color(0xFFFF9B9B),
                    onTap: () => _startRandomVideo(),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildCallCard(
                    title: 'By Interest',
                    subtitle: 'Find your vibe',
                    onlineCount: '234 online',
                    icon: Icons.favorite,
                    iconColor: Colors.white,
                    iconBgColor: const Color(0xFFB19CD9),
                    onTap: () {
                      // For now, trigger random - can add interest selector later
                      _startRandomVideo();
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildCallCard(
                    title: 'By Location',
                    subtitle: 'Meet nearby',
                    onlineCount: '123 online',
                    icon: Icons.location_on,
                    iconColor: Colors.white,
                    iconBgColor: const Color(0xFFFFD93D),
                    onTap: () {
                      // For now, trigger random - can add location filter later
                      _startRandomVideo();
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildCallCard(
                    title: 'By Mood',
                    subtitle: 'Match who feel you',
                    onlineCount: '890 online',
                    icon: Icons.sentiment_satisfied_alt,
                    iconColor: Colors.white,
                    iconBgColor: const Color(0xFFFFB6C1),
                    onTap: () {
                      // For now, trigger random - can add mood selector later
                      _startRandomVideo();
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Active Users Banner
            _buildActiveUsersBanner(),

            const SizedBox(height: 16),

            // Quick Tip Card
            _buildQuickTipCard(),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildCallCard({
    required String title,
    required String subtitle,
    required String onlineCount,
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: GlassContainer(
        padding: const EdgeInsets.all(20),
        borderRadius: BorderRadius.circular(24),
        color: Colors.white.withValues(alpha: 0.8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: iconBgColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(icon, color: iconColor, size: 40),
            ),
            const SizedBox(height: 16),

            // Title
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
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
                fontSize: 13,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),

            // Online Count
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: Colors.greenAccent[400],
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  onlineCount,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.greenAccent[700],
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveUsersBanner() {
    return GlassContainer(
      padding: const EdgeInsets.all(20),
      borderRadius: BorderRadius.circular(20),
      color: Colors.white.withValues(alpha: 0.8),
      child: Row(
        children: [
          // Emoji Avatars
          Stack(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFB347),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const Center(
                  child: Text('😊', style: TextStyle(fontSize: 20)),
                ),
              ),
              Positioned(
                left: 28,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFF9B7EDE),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Center(
                    child: Text('🎨', style: TextStyle(fontSize: 20)),
                  ),
                ),
              ),
              Positioned(
                left: 56,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF6B9D),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Center(
                    child: Text('✨', style: TextStyle(fontSize: 20)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 20),

          // Text Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '1,234 People Online',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '+89 joined in last hour',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          // Chevron
          Icon(Icons.chevron_right, color: Colors.grey[400], size: 24),
        ],
      ),
    );
  }

  Widget _buildQuickTipCard() {
    return GlassContainer(
      padding: const EdgeInsets.all(20),
      borderRadius: BorderRadius.circular(20),
      color: Colors.white.withValues(alpha: 0.8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Check Icon
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.green[50],
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.check_circle, color: Colors.green[400], size: 28),
          ),
          const SizedBox(width: 16),

          // Text Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Quick Tip',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryText,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Be yourself, smile, and have fun! The best connections happen naturally. ✨',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[700],
                    fontWeight: FontWeight.w500,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
