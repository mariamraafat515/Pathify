import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../screens/arab_institution_detail_screen.dart';
import '../screens/career_insight_detail_screen.dart';
import '../screens/career_insights_screen.dart';
import '../screens/college_detail_screen.dart';
import '../screens/community_stories_screen.dart';
import '../screens/compare_screen.dart';
import '../screens/explore_internships_screen.dart';
import '../screens/explore_universities_screen.dart';
import '../screens/feedback_screen.dart';
import '../screens/home_screen.dart';
import '../screens/internship_detail_screen.dart';
import '../screens/login_screen.dart';
import '../screens/chatbot_screen.dart';
import '../screens/onboarding_screen.dart';
import '../screens/profile_favorites_screen.dart';
import '../screens/profile_saved_stories_screen.dart';
import '../screens/program_detail_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/recommendations_screen.dart';
import '../screens/search_screen.dart';
import '../screens/sign_up_screen.dart';
import '../screens/splash_screen.dart';
import '../screens/survey_screen.dart';
import '../screens/university_detail_screen.dart';
import '../screens/notifications_screen.dart';
import '../screens/admin/admin_dashboard_screen.dart';
import '../screens/welcome_screen.dart';
import '../widgets/main_shell_scaffold.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

final GoRouter appRouter = GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: '/splash',
  routes: [
    GoRoute(
      path: '/splash',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/welcome',
      builder: (context, state) => const WelcomeScreen(),
    ),
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/signup',
      builder: (context, state) => const SignUpScreen(),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return MainShellScaffold(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/home',
              builder: (context, state) => const HomeScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/search',
              builder: (context, state) => const SearchScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/career-insights',
              builder: (context, state) => const CareerInsightsScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/community-stories',
              builder: (context, state) => const CommunitiesStoriesScreen(),
            ),
          ],
        ),
      ],
    ),
    // Root-stack routes (outside the shell)
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: '/explore-universities',
      builder: (context, state) => const ExploreUniversitiesScreen(),
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: '/profile',
      builder: (context, state) => const ProfileScreen(),
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: '/profile/favorites',
      builder: (context, state) => const ProfileFavoritesScreen(),
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: '/profile/saved-stories',
      builder: (context, state) => const ProfileSavedStoriesScreen(),
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: '/career-insight/:id',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return CareerInsightDetailScreen(insightId: id);
      },
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: '/compare',
      builder: (context, state) => const CompareScreen(),
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: '/recommendations',
      builder: (context, state) {
        final extra = state.extra;
        if (extra is Map<String, dynamic>) {
          final uid = extra['uid'] as String?;
          final answers = extra['answers'];
          if (uid != null && answers is Map<String, dynamic>) {
            return RecommendationsScreen(uid: uid, answers: answers);
          }
        }
        return const RecommendationsGateScreen();
      },
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: '/chatbot',
      builder: (context, state) => const ChatbotScreen(),
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: '/survey',
      builder: (context, state) => const SurveyScreen(),
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: '/feedback',
      builder: (context, state) => const FeedbackScreen(),
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: '/internships',
      builder: (context, state) => const ExploreInternshipsScreen(),
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: '/university/:uniId',
      builder: (context, state) {
        final id = state.pathParameters['uniId']!;
        return UniversityDetailScreen(universityId: id);
      },
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: '/internship/:jobId',
      builder: (context, state) {
        final id = state.pathParameters['jobId']!;
        return InternshipDetailScreen(jobId: id);
      },
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: '/college/:collegeId',
      builder: (context, state) {
        final id = state.pathParameters['collegeId']!;
        return CollegeDetailScreen(collegeId: id);
      },
      routes: [
        GoRoute(
          parentNavigatorKey: rootNavigatorKey,
          path: 'program/:programId',
          builder: (context, state) {
            final collegeId = state.pathParameters['collegeId']!;
            final programId = state.pathParameters['programId']!;
            return ProgramDetailScreen(
              collegeId: collegeId,
              programId: programId,
            );
          },
        ),
      ],
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: '/admin',
      builder: (context, state) => const AdminDashboardScreen(),
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: '/notifications',
      builder: (context, state) => const NotificationsScreen(),
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: '/arab-institution/:instId',
      builder: (context, state) {
        final id = state.pathParameters['instId']!;
        return ArabInstitutionDetailScreen(institutionId: id);
      },
    ),
  ],
);
