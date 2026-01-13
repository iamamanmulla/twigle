import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart'; // For Color
import '../models/group_model.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // --- Random Chat: Queue & Matching ---

  Future<void> joinQueue() async {
    final user = _auth.currentUser;
    if (user == null) return;

    // Add user to 'waiting_queue'
    await _firestore.collection('waiting_queue').doc(user.uid).set({
      'uid': user.uid,
      'timestamp': FieldValue.serverTimestamp(),
    });

    // Try to find a match immediately using a transaction
    await _attemptMatch(user.uid);
  }

  Future<void> leaveQueue() async {
    final user = _auth.currentUser;
    if (user == null) return;
    await _firestore.collection('waiting_queue').doc(user.uid).delete();
  }

  Future<void> _attemptMatch(String myUid) async {
    // This is a simplified matching logic using transactions to ensure atomicity.
    // In a high-scale app, this is better done via Cloud Functions to avoid collisions.

    // We try to find ONE other user in the queue who is NOT me.
    try {
      await _firestore.runTransaction((transaction) async {
        // Query for available users (limit 2 to see if there is someone else)
        // We order by timestamp to match the longest waiting user first
        final querySnapshot = await _firestore
            .collection('waiting_queue')
            .orderBy('timestamp')
            .limit(10) // Fetch a few to filter self
            .get();

        DocumentSnapshot? matchCandidate;

        for (var doc in querySnapshot.docs) {
          if (doc.id != myUid) {
            matchCandidate = doc;
            break;
          }
        }

        if (matchCandidate != null) {
          final otherUid = matchCandidate.id;

          // 1. Create a Private Session
          final sessionRef = _firestore.collection('private_sessions').doc();

          transaction.set(sessionRef, {
            'users': [myUid, otherUid],
            'createdAt': FieldValue.serverTimestamp(),
            'status': 'active',
          });

          // 2. Remove BOTH from waiting queue
          transaction.delete(_firestore.collection('waiting_queue').doc(myUid));
          transaction.delete(
            _firestore.collection('waiting_queue').doc(otherUid),
          );

          // 3. Notify users?
          // They will be listening to 'private_sessions' where array-contains their UID
        }
      });
    } catch (e) {
      // Transaction failed - likely collision is fine
    }
  }

  // Listen for MY active session
  Stream<QuerySnapshot> getMyActiveSession() {
    final user = _auth.currentUser;
    if (user == null) return const Stream.empty();

    return _firestore
        .collection('private_sessions')
        .where('users', arrayContains: user.uid)
        .where('status', isEqualTo: 'active')
        .snapshots();
  }

  Future<void> endSession(String sessionId) async {
    await _firestore.collection('private_sessions').doc(sessionId).update({
      'status': 'ended',
    });
  }

  // --- Unified Group Data ---

  // Mock data for now to match design. In real app, fetch from Firestore.
  final List<GroupModel> _mockGroups = [
    GroupModel(
      id: 'gaming',
      title: 'Gaming Squad',
      emoji: '🎮',
      bgColor: const Color(0xFF7C71F5), // Purple
      memberCount: 42,
      onlineCount: 45,
      description: 'Find teammates and discuss games',
    ),
    GroupModel(
      id: 'coffee',
      title: 'Coffee Lovers',
      emoji: '☕',
      bgColor: const Color(0xFFCF6515), // Brown/Orange
      memberCount: 38,
      onlineCount: 38,
      description: 'Latte art, brewing tips, and more',
    ),
    GroupModel(
      id: 'book',
      title: 'Book Club',
      emoji: '📚',
      bgColor: const Color(0xFF6B72F5), // Blue/Indigo
      memberCount: 33,
      onlineCount: 33,
      description: 'Weekly readings and discussions',
    ),
    GroupModel(
      id: 'travel',
      title: 'Travel Tales',
      emoji: '✈️',
      bgColor: const Color(0xFF00C895), // Green/Teal
      memberCount: 56,
      onlineCount: 56,
      description: 'Share your adventures',
    ),
  ];

  Future<List<GroupModel>> getTrendingGroups() async {
    // Return top 3 for dashboard
    return _mockGroups.take(3).toList();
  }

  Future<List<GroupModel>> getAllGroups() async {
    return _mockGroups;
  }

  // --- Public Chat Rooms (Legacy - to be replaced/merged) ---

  Future<void> createRoom(
    String name,
    String description,
    List<String> tags,
  ) async {
    final user = _auth.currentUser;
    if (user == null) return;

    await _firestore.collection('chat_rooms').add({
      'name': name,
      'name_lowercase': name.toLowerCase(), // For search
      'description': description,
      'tags': tags,
      'ownerId': user.uid,
      'createdAt': FieldValue.serverTimestamp(),
      'participants': [user.uid], // Owner auto-joins
    });
  }

  Stream<QuerySnapshot> getRooms(String searchQuery) {
    Query query = _firestore
        .collection('chat_rooms')
        .orderBy('createdAt', descending: true);

    if (searchQuery.isNotEmpty) {
      // Basic prefix search
      query = query
          .where(
            'name_lowercase',
            isGreaterThanOrEqualTo: searchQuery.toLowerCase(),
          )
          .where('name_lowercase', isLessThan: '${searchQuery.toLowerCase()}z');
    }

    return query.snapshots();
  }

  Future<void> joinRoom(String roomId) async {
    final user = _auth.currentUser;
    if (user == null) return;

    await _firestore.collection('chat_rooms').doc(roomId).update({
      'participants': FieldValue.arrayUnion([user.uid]),
    });
  }

  Future<void> leaveRoom(String roomId) async {
    final user = _auth.currentUser;
    if (user == null) return;

    await _firestore.collection('chat_rooms').doc(roomId).update({
      'participants': FieldValue.arrayRemove([user.uid]),
    });
  }

  // --- Messaging (Shared) ---

  // Works for both Session IDs and Room IDs if we treat them as "chatId"
  Stream<QuerySnapshot> getMessages(String chatId) {
    return _firestore
        .collection(
          'chats',
        ) // A central collection for messages might be better, OR subcollections
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  Future<void> sendMessage(String chatId, String text) async {
    final user = _auth.currentUser;
    if (user == null) return;

    await _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .add({
          'senderId': user.uid,
          'text': text,
          'timestamp': FieldValue.serverTimestamp(),
          'type': 'text',
        });
  }

  // --- Safety ---

  Future<void> reportEntity({
    required String reportedId, // User UID or Room UID
    required String reason,
    required String type, // 'user' or 'room'
  }) async {
    final user = _auth.currentUser;
    if (user == null) return;

    await _firestore.collection('reports').add({
      'reporterId': user.uid,
      'reportedId': reportedId,
      'reason': reason,
      'type': type,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }
}
