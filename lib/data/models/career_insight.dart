class CareerInsight {
  final String id;
  final String title;
  final String author;
  final String viewsLabel;
  final String iconEmoji;
  final String body;

  const CareerInsight({
    required this.id,
    required this.title,
    required this.author,
    required this.viewsLabel,
    required this.iconEmoji,
    this.body = '',
  });

  factory CareerInsight.fromMap(String id, Map<String, dynamic> m) {
    return CareerInsight(
      id: id,
      title: (m['title'] as String?) ?? '',
      author: (m['author'] as String?) ?? '',
      viewsLabel: (m['viewsLabel'] as String?) ?? '',
      iconEmoji: (m['iconEmoji'] as String?) ?? '📌',
      body: (m['body'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'title': title,
        'author': author,
        'viewsLabel': viewsLabel,
        'iconEmoji': iconEmoji,
        'body': body,
      };
}
