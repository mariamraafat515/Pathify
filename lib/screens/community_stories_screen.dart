import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../constants/index.dart';
import '../data/content_repository.dart';
import '../l10n/app_localizations.dart';
import '../data/models/community_story.dart';

class CommunitiesStoriesScreen extends StatelessWidget {
  const CommunitiesStoriesScreen({super.key});

  void _back(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final uid = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      backgroundColor: AppColors.bgWhite,
      body: StreamBuilder<List<CommunityStory>>(
        stream: ContentRepository.instance.watchCommunityStories(),
        builder: (context, snapshot) {
          final stories = snapshot.data;
          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppDimensions.paddingLarge,
                  AppDimensions.paddingMedium,
                  AppDimensions.paddingLarge,
                  8,
                ),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.arrow_back,
                              color: AppColors.textPrimary,
                            ),
                            onPressed: () => _back(context),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            l10n.communityStoriesTitle,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        snapshot.hasError
                            ? l10n.offlineContent
                            : l10n.communityStoriesSubtitle,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (!snapshot.hasData && !snapshot.hasError)
                const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (stories != null && uid != null)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppDimensions.paddingLarge,
                    8,
                    AppDimensions.paddingLarge,
                    40,
                  ),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final story = stories[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: _StoryCard(uid: uid, story: story),
                        );
                      },
                      childCount: stories.length,
                    ),
                  ),
                )
              else if (stories != null)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppDimensions.paddingLarge,
                    8,
                    AppDimensions.paddingLarge,
                    40,
                  ),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: _StoryCardReadOnly(story: stories[index]),
                        );
                      },
                      childCount: stories.length,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _StoryCardReadOnly extends StatelessWidget {
  const _StoryCardReadOnly({required this.story});

  final CommunityStory story;

  @override
  Widget build(BuildContext context) {
    return _StoryCardBody(
      story: story,
      savedSlot: Row(
        children: [
          Icon(Icons.favorite_outline, size: 18, color: Colors.grey.shade600),
          const SizedBox(width: 4),
          Text('${story.likes}',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
          const SizedBox(width: 16),
          Icon(Icons.comment_outlined, size: 18, color: Colors.grey.shade600),
          const SizedBox(width: 4),
          Text('${story.comments}',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
        ],
      ),
    );
  }
}

class _StoryCard extends StatelessWidget {
  const _StoryCard({required this.uid, required this.story});

  final String uid;
  final CommunityStory story;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool>(
      stream: ContentRepository.instance.watchStorySaved(uid, story.id),
      builder: (context, snap) {
        final saved = snap.data ?? false;
        return _StoryCardBody(
          story: story,
          savedSlot: Row(
            children: [
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: Icon(
                  saved ? Icons.bookmark : Icons.bookmark_border,
                  size: 22,
                  color: saved ? AppColors.primary : AppColors.textSecondary,
                ),
                onPressed: () async {
                  try {
                    await ContentRepository.instance.toggleStorySaved(
                      uid,
                      story.id,
                    );
                  } catch (_) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            AppLocalizations.of(context)!.storySavedError,
                          ),
                        ),
                      );
                    }
                  }
                },
              ),
              const SizedBox(width: 12),
              Icon(Icons.favorite_outline,
                  size: 18, color: Colors.grey.shade600),
              const SizedBox(width: 4),
              Text('${story.likes}',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
              const SizedBox(width: 16),
              Icon(Icons.comment_outlined,
                  size: 18, color: Colors.grey.shade600),
              const SizedBox(width: 4),
              Text('${story.comments}',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
            ],
          ),
        );
      },
    );
  }
}

class _StoryCardBody extends StatelessWidget {
  const _StoryCardBody({
    required this.story,
    required this.savedSlot,
  });

  final CommunityStory story;
  final Widget savedSlot;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgLightGrey,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(story.avatarEmoji, style: const TextStyle(fontSize: 40)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      story.name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      story.dateLabel,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            story.headline,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              savedSlot,
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: Icon(Icons.share_outlined,
                    size: 18, color: Colors.grey.shade600),
                onPressed: () => Share.share(
                  '${story.name} — ${story.headline}\n\nRead more on Pathify!',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
