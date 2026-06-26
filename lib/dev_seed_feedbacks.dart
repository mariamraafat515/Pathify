import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';

import 'data/default_content.dart';
import 'firebase_options.dart';

/// One-shot seed for Firestore collection `feedbacks`. Run:
/// `flutter run -t lib/dev_seed_feedbacks.dart -d windows`
///
/// Deploy updated [firestore.rules] first if writes are denied.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final db = FirebaseFirestore.instance;
  final batch = db.batch();

  for (final f in DefaultContent.feedbacks) {
    batch.set(
      db.collection('feedbacks').doc(f.id),
      {
        'name': f.name,
        'stars': f.stars,
        'review': f.review,
        'sortOrder': f.sortOrder,
      },
      SetOptions(merge: true),
    );
  }

  await batch.commit();
  // ignore: avoid_print
  print(
    'Done: wrote ${DefaultContent.feedbacks.length} documents to feedbacks/',
  );
  exit(0);
}
