import 'package:cloud_firestore/cloud_firestore.dart';

import 'chat_reference.dart';

/// A single message in the Pathify assistant conversation.
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.isGreeting = false,
    this.references = const [],
  });

  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final bool isGreeting;
  final List<ChatReference> references;

  factory ChatMessage.greeting({
    required String id,
    required String text,
    required DateTime timestamp,
  }) {
    return ChatMessage(
      id: id,
      text: text,
      isUser: false,
      timestamp: timestamp,
      isGreeting: true,
    );
  }

  factory ChatMessage.user({
    required String id,
    required String text,
    required DateTime timestamp,
  }) {
    return ChatMessage(
      id: id,
      text: text,
      isUser: true,
      timestamp: timestamp,
    );
  }

  factory ChatMessage.assistant({
    required String id,
    required String text,
    required DateTime timestamp,
    List<ChatReference> references = const [],
  }) {
    return ChatMessage(
      id: id,
      text: text,
      isUser: false,
      timestamp: timestamp,
      references: references,
    );
  }

  factory ChatMessage.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    final role = data['role'] as String? ?? 'assistant';
    final refsRaw = data['references'];
    final refs = refsRaw is List
        ? refsRaw
            .whereType<Map>()
            .map((e) => ChatReference.fromMap(Map<String, dynamic>.from(e)))
            .toList()
        : <ChatReference>[];

    return ChatMessage(
      id: doc.id,
      text: data['content'] as String? ?? '',
      isUser: role == 'user',
      timestamp: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isGreeting: data['isGreeting'] as bool? ?? false,
      references: refs,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'role': isUser ? 'user' : 'assistant',
      'content': text,
      'createdAt': Timestamp.fromDate(timestamp),
      if (isGreeting) 'isGreeting': true,
      if (references.isNotEmpty)
        'references': references.map((r) => r.toMap()).toList(),
    };
  }

  ChatMessage copyWith({String? text, List<ChatReference>? references}) {
    return ChatMessage(
      id: id,
      text: text ?? this.text,
      isUser: isUser,
      timestamp: timestamp,
      isGreeting: isGreeting,
      references: references ?? this.references,
    );
  }
}
