class Internship {
  final String id;
  final String title;
  final String company;
  final String duration;
  final String iconEmoji;
  final String description;
  final String? applyUrl;

  const Internship({
    required this.id,
    required this.title,
    required this.company,
    required this.duration,
    required this.iconEmoji,
    required this.description,
    this.applyUrl,
  });

  factory Internship.fromMap(String id, Map<String, dynamic> m) {
    return Internship(
      id: id,
      title: (m['title'] as String?) ?? '',
      company: (m['company'] as String?) ?? '',
      duration: (m['duration'] as String?) ?? '',
      iconEmoji: (m['iconEmoji'] as String?) ?? '💼',
      description: (m['description'] as String?) ??
          'Learn more about this opportunity and how to apply.',
      applyUrl: m['applyUrl'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
        'title': title,
        'company': company,
        'duration': duration,
        'iconEmoji': iconEmoji,
        'description': description,
        if (applyUrl != null) 'applyUrl': applyUrl,
      };
}
