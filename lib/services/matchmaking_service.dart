import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class MatchmakingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Main entry point: Try to find a match, or join the queue.
  /// Returns the sessionId if a match is found IMMEDIATELY (rare, usually requires waiting).
  /// If null is returned, it means we are now in the queue waiting.
  Future<String?> findPeer({String? targetInterest}) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception("User not logged in");

    return _firestore.runTransaction<String?>((transaction) async {
      // 1. Search for a waiting peer
      Query query = _firestore
          .collection('waiting_queue')
          .where('status', isEqualTo: 'waiting');

      if (targetInterest != null && targetInterest.isNotEmpty) {
        query = query.where('interest', isEqualTo: targetInterest);
      } else {
        // If random, maybe filter out those waiting for specific interests?
        // Or specific logic: "Random" matches with anyone who is also "Random" OR anyone who is "Any"?
        // For simplicity, if targetInterest is null, we match with ANYONE waiting.
      }

      // Order by timestamp to implement FIFO
      // Note: Firestore requires an index for this composite query (status + interest + timestamp)
      // If error occurs, might be index related.
      final snapshot = await query
          .orderBy('timestamp')
          .limit(10) // Fetch a few to ensure we don't pick ourselves
          .get();

      DocumentSnapshot? matchCandidate;
      for (var doc in snapshot.docs) {
        if (doc.id != user.uid) {
          matchCandidate = doc;
          break;
        }
      }

      if (matchCandidate != null) {
        // --- MATCH FOUND ---
        final peerUid = matchCandidate.id;

        // 1. Create Private Session
        final sessionRef = _firestore
            .collection('private_sessions')
            .doc(); // Auto-ID
        final sessionId = sessionRef.id;

        transaction.set(sessionRef, {
          'users': [user.uid, peerUid],
          'status': 'active',
          'createdAt': FieldValue.serverTimestamp(),
          'interest': targetInterest ?? 'random', // Tag the session
        });

        // 2. Delete Peer from Queue (Claim them)
        // Or set them to 'matched' if you want a reliable handoff, but delete is cleaner for now.
        transaction.delete(matchCandidate.reference);

        // 3. Ensure I am not in the queue (just in case)
        transaction.delete(
          _firestore.collection('waiting_queue').doc(user.uid),
        );

        return sessionId; // Immediate match!
      } else {
        // --- NO MATCH FOUND -> JOIN QUEUE ---
        final myDocRef = _firestore.collection('waiting_queue').doc(user.uid);

        transaction.set(myDocRef, {
          'uid': user.uid,
          'interest': targetInterest, // Can be null
          'status': 'waiting',
          'timestamp': FieldValue.serverTimestamp(),
        });

        return null; // Waiting...
      }
    });
  }

  /// Remove myself from the waiting queue
  Future<void> leaveQueue() async {
    final user = _auth.currentUser;
    if (user == null) return;
    await _firestore.collection('waiting_queue').doc(user.uid).delete();
  }

  /// Listen for a session where I am a participant
  Stream<QuerySnapshot> getMyActiveSession() {
    final user = _auth.currentUser;
    if (user == null) return const Stream.empty();

    return _firestore
        .collection('private_sessions')
        .where('users', arrayContains: user.uid)
        .where('status', isEqualTo: 'active')
        .snapshots();
  }

  /// End a session
  Future<void> endSession(String sessionId) async {
    await _firestore.collection('private_sessions').doc(sessionId).update({
      'status': 'ended',
    });
  }
}
