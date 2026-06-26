import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../constants/index.dart';
import '../data/content_repository.dart';
import '../data/models/review.dart';
import '../data/models/university.dart';
import '../l10n/app_localizations.dart';
import '../widgets/qa_section.dart';
import '../widgets/reviews_section.dart';

class UniversityDetailScreen extends StatelessWidget {
  const UniversityDetailScreen({super.key, required this.universityId});

  final String universityId;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<University?>(
      future: ContentRepository.instance.getUniversity(universityId),
      builder: (context, snap) {
        final l10n = AppLocalizations.of(context)!;
        if (snap.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final uni = snap.data;
        if (uni == null) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.universityTitle)),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(l10n.universityNotFound),
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: () => context.pop(),
                      child: Text(l10n.goBack),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        final uid = FirebaseAuth.instance.currentUser?.uid;
        return Scaffold(
          backgroundColor: Colors.white,
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 260,
                pinned: true,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => context.pop(),
                ),
                actions: [
                  if (uid != null)
                    StreamBuilder<bool>(
                      stream: ContentRepository.instance
                          .watchUniversityFavorite(uid, uni.id),
                      builder: (context, favSnap) {
                        final fav = favSnap.data ?? false;
                        return IconButton(
                          icon: Icon(
                            fav ? Icons.bookmark : Icons.bookmark_border,
                            color: fav ? AppColors.primary : null,
                          ),
                          onPressed: () async {
                            try {
                              await ContentRepository.instance
                                  .toggleUniversityFavorite(uid, uni.id);
                            } catch (_) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(l10n.favoriteUpdateError),
                                  ),
                                );
                              }
                            }
                          },
                        );
                      },
                    ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        uni.imageAsset,
                        fit: BoxFit.cover,
                      ),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.1),
                              Colors.black.withValues(alpha: 0.55),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        uni.name.replaceAll('\n', ' '),
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0D1B3E),
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        uni.description,
                        style: const TextStyle(
                          fontSize: 15,
                          height: 1.55,
                          color: Color(0xFF555555),
                        ),
                      ),
                      const SizedBox(height: 28),
                      if (uid == null)
                        Text(
                          l10n.signInToFavoriteUniversity,
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary.withValues(alpha: 0.9),
                          ),
                        ),
                      const SizedBox(height: 8),
                      QaSection(
                        targetType: ReviewTargetType.university,
                        targetId: uni.id,
                      ),
                      const SizedBox(height: 8),
                      ReviewsSection(
                        targetType: ReviewTargetType.university,
                        targetId: uni.id,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
