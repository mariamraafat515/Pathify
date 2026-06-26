/// Curated testimonial shown on Home (Firestore `feedbacks` collection).
class FeedbackEntry {
  final String id;
  final String name;
  final int stars;
  final String review;
  final int sortOrder;

  const FeedbackEntry({
    required this.id,
    required this.name,
    required this.stars,
    required this.review,
    this.sortOrder = 0,
  });

  factory FeedbackEntry.fromMap(String id, Map<String, dynamic> m) {
    final rawStars = m['stars'];
    var stars = 5;
    if (rawStars is int) {
      stars = rawStars.clamp(1, 5);
    } else if (rawStars is num) {
      stars = rawStars.round().clamp(1, 5);
    }
    return FeedbackEntry(
      id: id,
      name: (m['name'] as String?) ?? '',
      stars: stars,
      review: (m['review'] as String?) ?? '',
      sortOrder: (m['sortOrder'] as num?)?.toInt() ?? 0,
    );
  }
}
