import 'package:cloud_firestore/cloud_firestore.dart';

import 'default_content.dart';
import 'models/career_insight.dart';
import 'models/community_story.dart';
import 'models/feedback_entry.dart';
import 'models/internship.dart';
import 'models/university.dart';

/// Loads curated content from Firestore with bundled fallbacks.
class ContentRepository {
  ContentRepository._();
  static final ContentRepository instance = ContentRepository._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<University>> watchUniversities() {
    return _db
        .collection('universities')
        .orderBy('sortOrder')
        .snapshots()
        .map((snap) {
      if (snap.docs.isEmpty) return DefaultContent.universities;
      final list = <University>[];
      for (final d in snap.docs) {
        try {
          final data = d.data();
          list.add(University.fromMap(d.id, data));
        } catch (_) {
          continue;
        }
      }
      return list.isEmpty ? DefaultContent.universities : list;
    });
  }

  Future<University?> getUniversity(String id) async {
    try {
      final doc = await _db.collection('universities').doc(id).get();
      if (doc.exists && doc.data() != null) {
        return University.fromMap(doc.id, doc.data()!);
      }
    } catch (_) {}
    return DefaultContent.universityById(id);
  }

  Stream<List<Internship>> watchInternships() {
    return _db
        .collection('internships')
        .orderBy('sortOrder')
        .snapshots()
        .map((snap) {
      if (snap.docs.isEmpty) return DefaultContent.internships;
      final list = <Internship>[];
      for (final d in snap.docs) {
        try {
          list.add(Internship.fromMap(d.id, d.data()));
        } catch (_) {
          continue;
        }
      }
      return list.isEmpty ? DefaultContent.internships : list;
    });
  }

  Future<Internship?> getInternship(String id) async {
    try {
      final doc = await _db.collection('internships').doc(id).get();
      if (doc.exists && doc.data() != null) {
        return Internship.fromMap(doc.id, doc.data()!);
      }
    } catch (_) {}
    return DefaultContent.internshipById(id);
  }

  Stream<List<CareerInsight>> watchCareerInsights() {
    return _db
        .collection('career_insights')
        .orderBy('sortOrder')
        .snapshots()
        .map((snap) {
      if (snap.docs.isEmpty) return DefaultContent.careerInsights;
      final list = <CareerInsight>[];
      for (final d in snap.docs) {
        try {
          list.add(CareerInsight.fromMap(d.id, d.data()));
        } catch (_) {
          continue;
        }
      }
      return list.isEmpty ? DefaultContent.careerInsights : list;
    });
  }

  Future<CareerInsight?> getCareerInsight(String id) async {
    try {
      final doc = await _db.collection('career_insights').doc(id).get();
      if (doc.exists && doc.data() != null) {
        return CareerInsight.fromMap(doc.id, doc.data()!);
      }
    } catch (_) {}
    return DefaultContent.insightById(id);
  }

  Stream<List<CommunityStory>> watchCommunityStories() {
    return _db
        .collection('community_stories')
        .orderBy('sortOrder')
        .snapshots()
        .map((snap) {
      if (snap.docs.isEmpty) return DefaultContent.communityStories;
      final list = <CommunityStory>[];
      for (final d in snap.docs) {
        try {
          list.add(CommunityStory.fromMap(d.id, d.data()));
        } catch (_) {
          continue;
        }
      }
      return list.isEmpty ? DefaultContent.communityStories : list;
    });
  }

  /// Curated testimonials from Firestore collection `feedbacks` (fields: name, stars, review, sortOrder).
  /// Empty when there are no documents — seed via `flutter run -t lib/dev_seed_feedbacks.dart -d windows`.
  Stream<List<FeedbackEntry>> watchFeedbacks() {
    return _db
        .collection('feedbacks')
        .orderBy('sortOrder')
        .snapshots()
        .map((snap) {
      final list = <FeedbackEntry>[];
      for (final d in snap.docs) {
        try {
          list.add(FeedbackEntry.fromMap(d.id, d.data()));
        } catch (_) {
          continue;
        }
      }
      return list;
    });
  }

  /// User-submitted feedback (Firestore `feedback_submissions`). Requires auth.
  Future<void> submitFeedbackSubmission({
    required String uid,
    required String name,
    required int stars,
    required String review,
  }) async {
    await _db.collection('feedback_submissions').add({
      'uid': uid,
      'name': name.trim(),
      'stars': stars.clamp(1, 5),
      'review': review.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<bool> watchUniversityFavorite(String uid, String universityId) {
    return _db
        .collection('users')
        .doc(uid)
        .collection('favorites')
        .doc('university_$universityId')
        .snapshots()
        .map((s) => s.exists);
  }

  Future<void> toggleUniversityFavorite(String uid, String universityId) async {
    final ref = _db
        .collection('users')
        .doc(uid)
        .collection('favorites')
        .doc('university_$universityId');
    final snap = await ref.get();
    if (snap.exists) {
      await ref.delete();
    } else {
      await ref.set({
        'type': 'university',
        'targetId': universityId,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  Stream<bool> watchStorySaved(String uid, String storyId) {
    return _db
        .collection('users')
        .doc(uid)
        .collection('savedStories')
        .doc(storyId)
        .snapshots()
        .map((s) => s.exists);
  }

  Future<void> toggleStorySaved(String uid, String storyId) async {
    final ref =
        _db.collection('users').doc(uid).collection('savedStories').doc(storyId);
    final snap = await ref.get();
    if (snap.exists) {
      await ref.delete();
    } else {
      await ref.set({'savedAt': FieldValue.serverTimestamp()});
    }
  }

  /// All favorite documents for the signed-in user (universities, etc.).
  Stream<List<UserFavorite>> watchUserFavorites(String uid) {
    return _db
        .collection('users')
        .doc(uid)
        .collection('favorites')
        .snapshots()
        .map(
          (snap) => snap.docs.map(UserFavorite.fromDoc).toList(),
        );
  }

  /// Saved community story IDs for the signed-in user.
  Stream<Set<String>> watchSavedStoryIds(String uid) {
    return _db
        .collection('users')
        .doc(uid)
        .collection('savedStories')
        .snapshots()
        .map((snap) => snap.docs.map((d) => d.id).toSet());
  }
}

/// A row in `users/{uid}/favorites/{docId}`.
class UserFavorite {
  const UserFavorite({
    required this.docId,
    required this.type,
    required this.targetId,
  });

  final String docId;
  final String type;
  final String targetId;

  factory UserFavorite.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return UserFavorite(
      docId: doc.id,
      type: data['type'] as String? ?? 'university',
      targetId: data['targetId'] as String? ?? doc.id,
    );
  }

  String get routePath {
    switch (type) {
      case 'university':
        return '/university/$targetId';
      case 'college':
        return '/college/$targetId';
      case 'arab':
        return '/arab-institution/$targetId';
      default:
        return '/university/$targetId';
    }
  }
}
