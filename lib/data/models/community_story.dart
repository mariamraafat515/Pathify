class CommunityStory {
  final String id;
  final String name;
  final String headline;
  final String avatarEmoji;
  final String dateLabel;
  final int likes;
  final int comments;
  final String body;

  const CommunityStory({
    required this.id,
    required this.name,
    required this.headline,
    required this.avatarEmoji,
    required this.dateLabel,
    required this.likes,
    required this.comments,
    this.body = '',
  });

  factory CommunityStory.fromMap(String id, Map<String, dynamic> m) {
    return CommunityStory(
      id: id,
      name: (m['name'] as String?) ?? '',
      headline: (m['headline'] as String?) ?? '',
      avatarEmoji: (m['avatarEmoji'] as String?) ?? '👤',
      dateLabel: (m['dateLabel'] as String?) ?? '',
      likes: (m['likes'] as num?)?.toInt() ?? 0,
      comments: (m['comments'] as num?)?.toInt() ?? 0,
      body: (m['body'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'headline': headline,
        'avatarEmoji': avatarEmoji,
        'dateLabel': dateLabel,
        'likes': likes,
        'comments': comments,
        'body': body,
      };
}
