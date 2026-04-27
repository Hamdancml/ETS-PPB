import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/game_match.dart';

class MatchService {
  final CollectionReference _matchesRef =
      FirebaseFirestore.instance.collection('matches');

  String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  // CREATE
  Future<String> addMatch(GameMatch match) async {
    final doc = await _matchesRef.add(match.toMap());
    return doc.id;
  }

  // READ (stream real-time)
  Stream<List<GameMatch>> streamUserMatches() {
    if (_uid == null) return const Stream.empty();
    return _matchesRef
        .where('userId', isEqualTo: _uid)
        .orderBy('playedAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => GameMatch.fromDoc(d)).toList());
  }

  // READ (one-shot)
  Future<List<GameMatch>> getUserMatches() async {
    if (_uid == null) return [];
    final snap = await _matchesRef
        .where('userId', isEqualTo: _uid)
        .orderBy('playedAt', descending: true)
        .get();
    return snap.docs.map((d) => GameMatch.fromDoc(d)).toList();
  }

  // UPDATE
  Future<void> updateMatch(GameMatch match) async {
    if (match.id == null) throw Exception('Match id null, tidak bisa update');
    await _matchesRef.doc(match.id).update(match.toMap());
  }

  // DELETE
  Future<void> deleteMatch(String id) async {
    await _matchesRef.doc(id).delete();
  }
}
