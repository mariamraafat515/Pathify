import 'default_content.dart';
import 'local_explore_data.dart';
import 'models/chat_reference.dart';

/// Searchable Pathify entities the assistant can cite and the user can attach.
abstract final class ChatReferenceCatalog {
  ChatReferenceCatalog._();

  static List<ChatReference>? _all;

  static List<ChatReference> get all {
    _all ??= _build();
    return _all!;
  }

  static List<ChatReference> _build() {
    final items = <ChatReference>[];

    for (final c in LocalExploreData.aastmtColleges) {
      items.add(
        ChatReference(
          id: c.id,
          title: c.nameEn,
          subtitle: c.shortName,
          type: ChatReferenceType.college,
        ),
      );
    }
    for (final i in LocalExploreData.arabInstitutions) {
      items.add(
        ChatReference(
          id: i.id,
          title: i.nameEn,
          subtitle: i.countryName,
          type: ChatReferenceType.arabInstitution,
        ),
      );
    }
    for (final j in DefaultContent.internships) {
      items.add(
        ChatReference(
          id: j.id,
          title: j.title,
          subtitle: j.company,
          type: ChatReferenceType.internship,
        ),
      );
    }
    for (final ci in DefaultContent.careerInsights) {
      items.add(
        ChatReference(
          id: ci.id,
          title: ci.title,
          subtitle: ci.author,
          type: ChatReferenceType.careerInsight,
        ),
      );
    }
    return items;
  }

  static ChatReference? byId(String id, ChatReferenceType type) {
    for (final r in all) {
      if (r.id == id && r.type == type) return r;
    }
    return null;
  }

  static List<ChatReference> search(String query, {int limit = 40}) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) {
      return all.take(limit).toList();
    }
    final words = q.split(RegExp(r'\s+')).where((w) => w.length > 1).toList();

    int score(ChatReference r) {
      final hay =
          '${r.title} ${r.subtitle ?? ''} ${r.id}'.toLowerCase();
      var s = 0;
      for (final w in words) {
        if (hay.contains(w)) s += 2;
      }
      if (hay.startsWith(q)) s += 5;
      return s;
    }

    final ranked = all.map((r) => (ref: r, score: score(r))).toList()
      ..sort((a, b) => b.score.compareTo(a.score));

    return ranked
        .where((e) => e.score > 0)
        .take(limit)
        .map((e) => e.ref)
        .toList();
  }
}
