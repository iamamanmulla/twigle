import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class SessionProvider extends ChangeNotifier {
  Timer? _timer;
  int _remainingSeconds = 300; // 5 minutes
  bool _isGuest = false;

  int get remainingSeconds => _remainingSeconds;
  bool get isGuest => _isGuest;

  String get timerText {
    final minutes = (_remainingSeconds / 60).floor();
    final seconds = _remainingSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  void startSession(User user) {
    _isGuest = user.isAnonymous;
    _stopTimer(); // Reset existing timer if any

    if (_isGuest) {
      _remainingSeconds = 300;
      _startTimer();
    }
    notifyListeners();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        _remainingSeconds--;
        notifyListeners();
      } else {
        _stopTimer();
        _handleSessionExpiry();
      }
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  void _handleSessionExpiry() async {
    // Session expired for guest
    // Use a GlobalKey or a callback to handle navigation/dialog if needed,
    // but typically the UI triggering this provider listens to it.
    // However, handling "signOut" and "Navigation" from a provider is tricky without context.
    // A better approach is to set a flag 'expired' and let the UI react.

    await FirebaseAuth.instance.signOut();
    notifyListeners();
  }

  // Method to check if session is expired (useful for UI reaction)
  bool get isSessionExpired => _isGuest && _remainingSeconds == 0;

  void stopSession() {
    _stopTimer();
    _isGuest = false;
    _remainingSeconds = 300;
    notifyListeners();
  }

  @override
  void dispose() {
    _stopTimer();
    super.dispose();
  }
}
