import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:async';

class UserProvider with ChangeNotifier {
  Map<String, dynamic>? _userData;
  StreamSubscription<DocumentSnapshot>? _subscription;

  Map<String, dynamic>? get userData => _userData;

  bool get isPremium => _userData?['isPremium'] ?? false;
  String get subscriptionTier => _userData?['subscriptionTier'] ?? 'free';

  // Called when Auth State changes (from main.dart or wrapper)
  void setUser(User? firebaseUser) {
    _subscription?.cancel();

    if (firebaseUser == null) {
      _userData = null;
      notifyListeners();
      return;
    }

    if (firebaseUser.isAnonymous) {
      _userData = {
        'uid': firebaseUser.uid,
        'isGuest': true,
        'subscriptionTier': 'free',
        'isPremium': false,
      };
      notifyListeners();
      return;
    }

    // Listen to real-time updates from Firestore
    _subscription = FirebaseFirestore.instance
        .collection('users')
        .doc(firebaseUser.uid)
        .snapshots()
        .listen((snapshot) {
          if (snapshot.exists) {
            _userData = snapshot.data();
            notifyListeners();
          }
        });
  }

  // Mock Upgrade Function
  Future<void> upgradeToPremium() async {
    if (_userData == null || _userData!['uid'] == null) return;

    // In a real app, this would be a server-side call or webhook response
    String uid = _userData!['uid'];

    try {
      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        'subscriptionTier': 'premium',
        'isPremium': true,
        'subscriptionExpiry': DateTime.now()
            .add(const Duration(days: 30))
            .toIso8601String(),
      });
      // The listener above will auto-update the UI
    } catch (e) {
      // Error upgrading user
      rethrow;
    }
  }

  // Update Profile Data
  Future<void> updateProfile({
    String? username,
    List<String>? interests,
    String? photoUrl,
    String? location,
    String? bio,
  }) async {
    if (_userData == null || _userData!['uid'] == null) return;

    String uid = _userData!['uid'];
    Map<String, dynamic> data = {};
    if (username != null) data['username'] = username;
    if (interests != null) data['interests'] = interests;
    if (photoUrl != null) data['photoUrl'] = photoUrl;
    if (location != null) data['location'] = location;
    if (bio != null) data['bio'] = bio;

    if (data.isNotEmpty) {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .update(data);
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
