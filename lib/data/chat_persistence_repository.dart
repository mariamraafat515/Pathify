import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'models/chat_message.dart';

/// Persists chat history per authenticated user under
/// `users/{uid}/chat_messages/{messageId}`.
abstract final class ChatPersistenceRepository {
  ChatPersistenceRepository._();

  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  static String? get currentUid => FirebaseAuth.instance.currentUser?.uid;

  static CollectionReference<Map<String, dynamic>> _messages(String uid) =>
      _db.collection('users').doc(uid).collection('chat_messages');

  static Future<List<ChatMessage>> loadRecent(
    String uid, {
    int limit = 150,
  }) async {
    final snap = await _messages(uid)
        .orderBy('createdAt', descending: false)
        .limit(limit)
        .get();
    return snap.docs.map(ChatMessage.fromFirestore).toList();
  }

  static Future<void> saveMessage(String uid, ChatMessage message) async {
    await _messages(uid).doc(message.id).set(message.toFirestore());
  }

  static Future<void> clearAll(String uid) async {
    const pageSize = 100;
    while (true) {
      final snap = await _messages(uid).limit(pageSize).get();
      if (snap.docs.isEmpty) return;
      final batch = _db.batch();
      for (final doc in snap.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
      if (snap.docs.length < pageSize) return;
    }
  }

  static String newMessageId(String uid) => _messages(uid).doc().id;
}
