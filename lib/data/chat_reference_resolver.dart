import 'default_content.dart';
import 'local_explore_data.dart';
import 'models/chat_reference.dart';

/// Finds Pathify entities mentioned in a query, context, or attached topic.
abstract final class ChatReferenceResolver {
  ChatReferenceResolver._();

  static List<ChatReference> resolve({
    required String userMessage,
    required String answerText,
    String? contextChunks,
    ChatReference? attached,
    int maxItems = 4,
  }) {
    final found = <String, ChatReference>{};

    void add(ChatReference? ref) {
      if (ref == null || ref.id.isEmpty) return;
      found['${ref.type.name}:${ref.id}'] = ref;
    }

    if (attached != null) add(attached);

    final blob = '$userMessage\n$answerText\n${contextChunks ?? ''}'
        .toLowerCase();

    for (final c in LocalExploreData.aastmtColleges) {
      if (_matchesCollege(blob, c.id, c.nameEn, c.shortName)) {
        add(
          ChatReference(
            id: c.id,
            title: c.nameEn,
            subtitle: c.shortName,
            type: ChatReferenceType.college,
          ),
        );
      }
    }

    for (final i in LocalExploreData.arabInstitutions) {
      if (_textHits(blob, i.nameEn) || blob.contains(i.id.toLowerCase())) {
        add(
          ChatReference(
            id: i.id,
            title: i.nameEn,
            subtitle: i.countryName,
            type: ChatReferenceType.arabInstitution,
          ),
        );
      }
    }

    for (final j in DefaultContent.internships) {
      if (_textHits(blob, j.title) || _textHits(blob, j.company)) {
        add(
          ChatReference(
            id: j.id,
            title: j.title,
            subtitle: j.company,
            type: ChatReferenceType.internship,
          ),
        );
      }
    }

    for (final ci in DefaultContent.careerInsights) {
      if (_textHits(blob, ci.title)) {
        add(
          ChatReference(
            id: ci.id,
            title: ci.title,
            subtitle: ci.author,
            type: ChatReferenceType.careerInsight,
          ),
        );
      }
    }

    // IDs embedded in knowledge context (e.g. "ID: EG-AASTMT-CIT")
    final idPattern = RegExp(
      r'\b(EG-AASTMT-[A-Z]+|EG-[A-Z0-9-]+|SA-[A-Z0-9-]+|tech_google|design_meta|build_career|skills_2024|transition|balance)\b',
      caseSensitive: false,
    );
    for (final m in idPattern.allMatches(blob)) {
      final id = m.group(0)!;
      add(_refForRawId(id));
    }

    final list = found.values.toList();
    if (list.length <= maxItems) return list;
    return list.take(maxItems).toList();
  }

  static ChatReference? _refForRawId(String id) {
    final upper = id.toUpperCase();
    if (upper.startsWith('EG-AASTMT-')) {
      for (final c in LocalExploreData.aastmtColleges) {
        if (c.id.toUpperCase() == upper) {
          return ChatReference(
            id: c.id,
            title: c.nameEn,
            subtitle: c.shortName,
            type: ChatReferenceType.college,
          );
        }
      }
    }
    for (final i in LocalExploreData.arabInstitutions) {
      if (i.id.toUpperCase() == upper) {
        return ChatReference(
          id: i.id,
          title: i.nameEn,
          subtitle: i.countryName,
          type: ChatReferenceType.arabInstitution,
        );
      }
    }
    for (final j in DefaultContent.internships) {
      if (j.id.toLowerCase() == id.toLowerCase()) {
        return ChatReference(
          id: j.id,
          title: j.title,
          subtitle: j.company,
          type: ChatReferenceType.internship,
        );
      }
    }
    for (final ci in DefaultContent.careerInsights) {
      if (ci.id.toLowerCase() == id.toLowerCase()) {
        return ChatReference(
          id: ci.id,
          title: ci.title,
          subtitle: ci.author,
          type: ChatReferenceType.careerInsight,
        );
      }
    }
    return null;
  }

  static bool _matchesCollege(
    String blob,
    String id,
    String nameEn,
    String? shortName,
  ) {
    if (blob.contains(id.toLowerCase())) return true;
    if (shortName != null && shortName.length >= 2) {
      if (blob.contains(' ${shortName.toLowerCase()} ')) return true;
    }
    final significant = nameEn
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((w) => w.length > 4)
        .take(3);
    var hits = 0;
    for (final w in significant) {
      if (blob.contains(w)) hits++;
    }
    return hits >= 2;
  }

  static bool _textHits(String blob, String phrase) {
    final p = phrase.trim().toLowerCase();
    if (p.length < 4) return false;
    return blob.contains(p);
  }
}
