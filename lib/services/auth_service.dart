import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  FirebaseAuth get auth => _auth;

  // Sign Up with Email & Password + Save to Firestore
  Future<User?> signUp({
    required String email,
    required String password,
    required String username,
    required int age,
    required String gender,
  }) async {
    try {
      // 1. Create User
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      User? user = result.user;

      if (user != null) {
        // 2. Save Details to Firestore
        await _firestore.collection('users').doc(user.uid).set({
          'uid': user.uid,
          'username': username,
          'email': email,
          'age': age,
          'gender': gender,
          'isGuest': false,
          'createdAt': FieldValue.serverTimestamp(),
          'subscriptionTier': 'free',
          'isPremium': false,
          'subscriptionExpiry': null,
        });

        // Force Sign Out so user must log in manually
        await _auth.signOut();
      }
      return user;
    } catch (e) {
      // Handle or rethrow errors
      rethrow;
    }
  }

  // Log In with Email & Password
  Future<User?> login({required String email, required String password}) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user;
    } catch (e) {
      rethrow;
    }
  }

  // Sign In as Guest
  Future<User?> signInGuest() async {
    try {
      UserCredential result = await _auth.signInAnonymously();
      // We don't necessarily need to write to Firestore for guests,
      // or we can write with isGuest: true if needed later.
      // For now, per requirements: "Do not write them to Firestore yet, or write them with isGuest: true."
      // I will skip writing to Firestore for simplicity unless needed.
      return result.user;
    } catch (e) {
      rethrow;
    }
  }

  // Sign Out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Stream of auth changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();
}
