/// A tappable Pathify data source linked to an assistant (or user) message.
enum ChatReferenceType {
  college,
  arabInstitution,
  internship,
  careerInsight,
}

class ChatReference {
  const ChatReference({
    required this.id,
    required this.title,
    required this.type,
    this.subtitle,
  });

  final String id;
  final String title;
  final ChatReferenceType type;
  final String? subtitle;

  factory ChatReference.fromMap(Map<String, dynamic> map) {
    final typeName = map['type'] as String? ?? 'college';
    return ChatReference(
      id: map['id'] as String? ?? '',
      title: map['title'] as String? ?? '',
      type: ChatReferenceType.values.firstWhere(
        (t) => t.name == typeName,
        orElse: () => ChatReferenceType.college,
      ),
      subtitle: map['subtitle'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'type': type.name,
        if (subtitle != null) 'subtitle': subtitle,
      };

  @override
  bool operator ==(Object other) =>
      other is ChatReference && other.id == id && other.type == type;

  @override
  int get hashCode => Object.hash(id, type);
}
