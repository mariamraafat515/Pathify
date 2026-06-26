# Pathify — implementation notes (thesis vs codebase)

This document records how the **Flutter + Firebase** graduation app maps to the SRS in `Graduation_Project_pathify__CCIT  (2).pdf` and `memory.md`.

## Stack deviation (deliberate)

| Thesis (PDF) | This repository |
|--------------|-----------------|
| Django REST backend | **Cloud Firestore** + client repositories |
| Vue.js web frontend | **Flutter** (Android / iOS / Web / Windows) |
| MySQL / PostgreSQL | **Firestore** document database |
| SVD via Scikit-learn / Surprise | **`SvdRecommendationEngine` stub** → rule-based `LocalRecommendationEngine`; optional Gemini |
| RAG chatbot | **`ChatbotRepository`** with offline KB + optional Gemini |
| Email + push notifications | **In-app** `users/{uid}/notifications` + `DeadlineAlertService` stub; FCM not wired |

These choices keep the project deployable as a single Flutter repo within the graduation timeline while preserving traceable REQ IDs.

## Feature traceability (high level)

| REQ area | Implementation |
|----------|----------------|
| Auth & RBAC | Firebase Auth; `users.role` = student / reviewer / uni_admin / system_admin |
| Catalog browse/search | `ExploreRepository`, `SearchScreen`, `SearchFilters` |
| Comparison | `CompareScreen`; financial row uses nested `financial_estimate/main` via `CollegeCompareFinancial` |
| Survey + recommendations | `SurveyScreen` → `SvdRecommendationEngine` / Gemini → `RecommendationsScreen` |
| Reviews & Q&A | `reviews`, `questions` collections; admin moderation |
| Career insights (5.7.x) | `programs/{id}/career_prospects/main`; `ProgramCareerPage`; INSIGHTS labor-market tab |
| Financial estimate (5.4.4) | `ProgramFinancialEstimate`; city toggle on program page |
| Notifications (5.6.x) | In-app bell; profile prefs; admission deadline alert once per user |
| i18n / RTL | `app_en.arb`, `app_ar.arb`; `Directionality` in `main.dart` |
| Audit | `audit_logs` on admin catalog writes |

## Firestore schema (career module)

```
aastmt_colleges/{collegeId}
  └── programs/{programId}
        ├── career_prospects/main
        └── financial_estimate/main
```

Seed: `flutter run -t lib/dev_seed_all.dart` (includes career data) or `lib/dev_seed_career_prospects.dart`.

**Requires** `users/{seedUid}.role = system_admin` before writing subcollections.

## SVD (future work)

Enable `SvdRecommendationEngine.enabled` and implement a Cloud Function that:

1. Builds a sparse user–program matrix from survey saves and favorites.
2. Runs truncated SVD (k=8 latent factors).
3. Returns ranked college IDs with confidence scores.

Until then, the rule-based engine satisfies demo and defense with explainable justifications.

## Notifications (future work)

- **FCM**: add `firebase_messaging`, store device tokens on `users/{uid}`, send from Cloud Scheduler on deadline dates.
- **Email**: Firebase Trigger Email extension or SendGrid from Cloud Functions.

Current `DeadlineAlertService` writes one in-app admission reminder when essential alerts are enabled.

## Testing

```bash
flutter test test/career_prospects_model_test.dart
flutter test test/feature_tests.dart
```

## References

- Data methodology: `docs/CAREER_INSIGHTS_DATA.md`
- Local setup: `SETUP.md`
