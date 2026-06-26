# CHAPTER 6

# IMPLEMENTATION

---

## 6.1 Introduction to Implementation

This chapter describes how the Pathify decision-support system was built in software. Chapters 4 and 5 presented the requirements, architecture, and detailed design of the system as specified in the Software Requirements Specification (SRS). Chapter 6 bridges that design to the working product: the technologies chosen, the structure of the codebase, the Firebase data model, and the implementation of each functional module with traceability to SRS requirement identifiers.

Pathify targets Egyptian high-school students—particularly in Alexandria and Cairo—who need structured guidance when choosing universities, colleges, and academic programs. The implemented product is a cross-platform client application backed by Google Firebase, with optional integration to Google Gemini for enhanced recommendations and conversational assistance. The implementation followed an iterative approach aligned with the thesis development plan: (1) foundation—authentication, catalog browsing, and search; (2) personalization—student profiling and recommendations; (3) comparison, career insights, financial tools, and bilingual user interface; and (4) community features, notifications, administration, and security hardening.

The repository is organized as a single Flutter project (`pathify`) containing presentation screens, data repositories, shared widgets, localization resources, Firebase configuration, and development seed utilities. Table 6.1 summarizes the mapping between SRS modules (Appendix A, Section 3) and the primary implementation artifacts.

**Table 6.1 — SRS module to implementation mapping**

| SRS module | Description | Primary implementation |
|------------|-------------|------------------------|
| 3.1 | Authentication and profile management | Firebase Auth, `users` collection, ProfileScreen |
| 3.2 | Student aptitude assessment | SurveyScreen, SurveyRepository, Firestore `surveys` |
| 3.3 | Centralized university/program database | `aastmt_colleges`, `arab_institutions`, LocalExploreData |
| 3.4 | Advanced search and filtering | SearchScreen, SearchFilters, ExploreRepository |
| 3.5 | Side-by-side comparison | CompareScreen, CollegeCompareFinancial |
| 3.6 | AI recommendation engine | LocalRecommendationEngine, SvdRecommendationEngine stub, Gemini |
| 3.7 | AI-powered chatbot | ChatbotRepository, ChatbotScreen |
| 3.8 | Career insights and financial estimation | career_prospects, financial_estimate subcollections |
| 3.9 | Reviews, ratings, mentoring | reviews, questions collections, moderation |
| 3.10 | Notifications and academic alerts | NotificationRepository, DeadlineAlertService |

A deliberate deviation exists between the thesis design document—which specifies Django REST, Vue.js, and a relational database—and the delivered implementation, which uses Flutter and Firebase for faster cross-platform delivery within the graduation timeline. Section 6.10 documents these deviations explicitly; the functional intent of the SRS is preserved through equivalent modules and requirement traceability.

---

## 6.2 System Architecture and Technology Stack

### 6.2.1 Logical architecture

Pathify follows a three-tier logical architecture adapted for a mobile-first, backend-as-a-service deployment:

1. **Presentation tier** — Flutter widgets and screens (`lib/screens`, `lib/widgets`) render the user interface, handle input validation, and react to asynchronous data streams from repositories.

2. **Application / data tier** — Repository classes (`lib/data`) encapsulate business logic, map Firestore documents to typed Dart models, and provide fallbacks when the network or Firebase is unavailable.

3. **Infrastructure tier** — Google Firebase services (Authentication, Cloud Firestore, Storage, App Check) and optional Google Gemini API supply persistence, identity, file storage, abuse protection, and generative AI.

Communication between the Flutter client and Firebase uses the official Firebase SDK over HTTPS (TLS). No custom REST server was deployed; Firestore security rules enforce authorization at the database boundary, replacing server-side middleware that would have been implemented in Django in the original design.

**Figure 6.1 — Logical architecture (description for diagram)**

*Top layer:* User on Android / iOS / Web / Windows → Flutter UI (Material Design).

*Middle layer:* Repositories (ContentRepository, ExploreRepository, SurveyRepository, RecommendationRepository, ReviewRepository, ChatbotRepository, etc.).

*Bottom layer:* Firebase Auth | Cloud Firestore | Firebase Storage | App Check | (optional) Gemini API.

### 6.2.2 Technology stack

**Table 6.2 — Implemented technology stack**

| Layer | Technology | Version / notes |
|-------|------------|-----------------|
| Client framework | Flutter | Dart SDK ^3.0.0 |
| Navigation | go_router | Declarative routes, shell navigation |
| Backend | Firebase | Project: pathify-b255b |
| Authentication | Firebase Authentication | Email/password |
| Database | Cloud Firestore | Document-oriented NoSQL |
| File storage | Firebase Storage | Profile avatars |
| Security | Firebase App Check | Debug provider (dev); Play Integrity / Device Check (prod) |
| Localization | flutter gen-l10n | English and Arabic (RTL) |
| AI (optional) | Google Gemini | Direct API or Firebase AI / Vertex |
| Connectivity | connectivity_plus | Network awareness |
| Fonts | google_fonts | Typography |

### 6.2.3 Project structure

The source tree is organized by responsibility:

- **`lib/main.dart`** — Application entry: Firebase initialization, App Check activation, locale and auth listeners, MaterialApp.router configuration.

- **`lib/router/app_router.dart`** — Central route table: splash, welcome, onboarding, authentication, main shell (HOME, SEARCH, INSIGHTS, STORIES), and deep links to college/program detail, survey, recommendations, compare, chatbot, profile, admin, and notifications.

- **`lib/screens/`** — One screen widget per major user journey (approximately 25 screens).

- **`lib/data/`** — Repositories, models, seed scripts, recommendation engines, and bundled local data (`local_explore_data.dart`, `local_career_demand.dart`).

- **`lib/widgets/`** — Reusable UI: career section, reviews, Q&A, financial card, form controls, main shell scaffold.

- **`lib/l10n/`** — ARB localization files (`app_en.arb`, `app_ar.arb`) and generated localizations.

- **`assets/images/`** — College branding images and logos.

- **`firestore.rules`** / **`storage.rules`** — Security policies deployed via Firebase CLI.

- **`lib/dev_seed_all.dart`**, **`lib/dev_seed_career_prospects.dart`** — One-shot seed utilities for catalog and career data (admin role required).

### 6.2.4 Navigation and user flow

The application opens at `/splash`, then proceeds to `/welcome` and an optional three-page `/onboarding` tour. Users may browse as guests or authenticate via `/login` and `/signup`. The primary experience uses a **StatefulShellRoute** with four bottom tabs:

- **HOME** (`/home`) — Dashboard, shortcuts to survey, chatbot, explore, and feedback.

- **EXPLORE / SEARCH** (`/search`) — Keyword and filter search across institutions.

- **INSIGHTS** (`/career-insights`) — Labor-market program browse and editorial career guides.

- **STORIES** (`/community-stories`) — Community narratives and saved content.

Stack routes outside the shell include college detail (`/college/:collegeId`), nested program detail (`/college/:collegeId/program/:programId`), Arab institution detail, comparison (`/compare`), survey (`/survey`), recommendations (`/recommendations`), chatbot (`/chatbot`), profile, favorites, notifications, and admin dashboard (`/admin`).

This structure satisfies the SRS expectation of responsive, task-oriented navigation while keeping deep links stable for sharing and thesis demonstration.

---

## 6.3 Data Layer and Database Implementation

### 6.3.1 Firestore document model

The thesis ERD described relational entities (Students, Universities, Programs, Reviews, Notifications). The implementation maps the same concepts to Firestore collections and nested subcollections. Table 6.3 lists the principal paths.

**Table 6.3 — Firestore collections and subcollections**

| Entity | Firestore path | Key fields | SRS reference |
|--------|----------------|------------|---------------|
| User profile | `users/{uid}` | name, email, role, locale, survey progress, notification prefs | REQ-5.1.x, RBAC |
| Favorites | `users/{uid}/favorites/{id}` | type, targetId | REQ-5.6.1 (favorited programs) |
| Chat history | `users/{uid}/chat_messages/{id}` | role, content, createdAt | Module 3.7 |
| Notifications | `users/{uid}/notifications/{id}` | title, body, read, type | REQ-5.6.x |
| AASTMT college | `aastmt_colleges/{collegeId}` | nameEn, nameAr, accentArgb, programs[] | Module 3.3 |
| Program metadata | `aastmt_colleges/{id}/programs/{programId}` | nameEn, level, durationYears | Module 3.3 |
| Career prospects | `.../programs/{id}/career_prospects/main` | jobTitles, salaryEgp, futureTrends, dataStatus | REQ-5.7.x |
| Financial estimate | `.../programs/{id}/financial_estimate/main` | tuition, living costs, dataStatus | REQ-5.4.4 |
| Arab institution | `arab_institutions/{id}` | countryId, nameEn, nameAr | Extended catalog |
| University (legacy) | `universities/{id}` | name, imageAsset | Default browse |
| Review | `reviews/{reviewId}` | targetType, targetId, stars, text, status | REQ-5.5.x |
| Question | `questions/{questionId}` | targetType, question, status | Module 3.9 |
| Survey template | `surveys/pathify_placement_v1` | questions[], schemaVersion | REQ-5.1.x |
| Career insight (editorial) | `career_insights/{id}` | title, author, content | INSIGHTS guides tab |
| Community story | `community_stories/{id}` | name, headline, likes | STORIES tab |
| Internship | `internships/{id}` | title, company, description | Home carousel |
| Feedback (curated) | `feedbacks/{id}` | name, stars, review | Home testimonials |
| Audit log | `audit_logs/{logId}` | action, actor, timestamp | REQ-5.3.4 |

Program-level career and financial data are stored in nested subcollections rather than flat documents. This supports independent updates, admin validation per program, and collection-group queries for the INSIGHTS labor-market tab (`collectionGroup('career_prospects')` filtered by `dataStatus == 'available'`).

### 6.3.2 Security rules

Authorization is enforced in `firestore.rules`:

- **Public read** on catalog collections (`aastmt_colleges`, `arab_institutions`, `universities`, internships, career_insights, community_stories, surveys, reviews, questions).

- **User-owned write** on `users/{uid}` and subcollections (favorites, chat_messages, notifications) when `request.auth.uid == uid`.

- **Admin write** on catalog and moderation fields when `users/{uid}.role` is `uni_admin` or `system_admin`.

- **Review/question create** by signed-in users with `status == 'pending'`; **update** (approve/reject) by admins only.

- **Collection-group rules** for `career_prospects` and `financial_estimate` to allow INSIGHTS queries across all programs.

Career prospect writes validate `schemaVersion`, `dataStatus` in `['available','unavailable']`, and employment rate bounds when data is available—preventing invalid admin uploads.

### 6.3.3 Data seeding and local fallbacks

Initial catalog and career data are loaded using development entry points:

```text
flutter run -t lib/dev_seed_all.dart
flutter run -t lib/dev_seed_career_prospects.dart
```

The seeding user must have `role: system_admin` in Firestore before subcollection writes succeed. Career salary and demand figures in `dev_seed_career_prospects.dart` cite external sources (WageIndicator Egypt, Glassdoor Egypt, LinkedIn Salary, MCIT, AASTMT admissions) with retrieval date 2026-05-12.

When Firestore is empty or unreachable, bundled Dart constants provide continuity:

- **`local_explore_data.dart`** — Full AASTMT college and program catalog with bilingual names.

- **`default_content.dart`** — Fallback universities, internships, stories for home screen.

- **`local_career_demand.dart`** — Offline demand-level map for INSIGHTS filters (high/medium/low).

This satisfies the thesis goal of limited offline access to essential content (NF-3.x) without a full offline-first sync engine.

### 6.3.4 Firebase Storage

Profile photos upload to `profile_images/{uid}/avatar.jpg`. Rules in `storage.rules` restrict writes to the authenticated owner. The URL is stored in Firebase Auth `photoURL` and `users/{uid}.photoURL` for display on ProfileScreen and sign-up.

---

## 6.4 Authentication, Authorization, and User Profile Management

### 6.4.1 Authentication

Firebase Authentication provides email/password registration and sign-in (`SignUpScreen`, `LoginScreen`). On successful registration, a Firestore document is created at `users/{uid}` with default role `student`. Password hashing and credential storage are delegated to Firebase; no passwords are stored in Firestore (NF-2.x).

Firebase App Check is activated at startup to reduce abuse of backend resources. In debug builds, a debug token is registered in the Firebase Console; production builds use Play Integrity (Android) and Device Check (iOS).

Social login (Google/Facebook OAuth) described in the SRS is reserved for future work; the current release focuses on email authentication for thesis demonstration reliability.

### 6.4.2 Role-based access control

Four roles are defined in `user_role.dart` and mirrored in Firestore:

| Role | Firestore value | Capabilities |
|------|-----------------|--------------|
| Student | `student` | Browse, survey, favorites, reviews (pending), Q&A |
| Reviewer | `reviewer` | Same as student; semantic distinction for alumni reviewers |
| University admin | `uni_admin` | Catalog CRUD, career/financial data, moderation |
| System admin | `system_admin` | Full admin + seed scripts + audit |

`UserRoleService` caches and streams the current user's role from `users/{uid}.role`. Admin routes (`/admin`) and Firestore writes consult this role both in the client UI and in security rules (`isAdmin()`, `isSystemAdmin()`).

### 6.4.3 Profile management

`ProfileScreen` allows editing display name, uploading an avatar (image_picker → Storage), switching language (English/Arabic persisted to `users/{uid}.locale` and applied via `pathifyLocale`), managing notification preferences, viewing favorites and saved stories, and signing out. Account deletion removes user subcollections and the user document per GDPR-style consent principles stated in the thesis.

Authenticated features (survey persistence, favorites, chat history, personalized recommendations save) require a signed-in user; guest users can browse catalogs and read public reviews.

---

## 6.5 Student Profiling and Recommendation Engine

### 6.5.1 Survey implementation (REQ-5.1.x)

The placement survey is implemented in `SurveyScreen` with data driven by `SurveyRepository.loadActiveSurveyForUi()`, which reads `surveys/pathify_placement_v1` from Firestore (fallback to bundled `survey_questions.dart` if missing).

Features implemented:

- **Multi-step questionnaire** with progress indicator and Back/Next navigation.

- **Field validation** — numeric ranges, required fields, single-decimal formatter for grade inputs; invalid answers block advancement (REQ-5.1 validation).

- **Partial save and resume** — answers and current step index stored on `users/{uid}`; restored on return (REQ-5.1.6).

- **Completion trigger** — on final submit, answers passed to `/recommendations` with user id.

Survey questions cover interests, academic strengths, budget sensitivity, location preference, and language of instruction—aligned with the SRS student profiling module.

### 6.5.2 Recommendation pipeline (REQ-5.2.x)

**Figure 6.2 — Recommendation data flow**

1. User completes survey → `Map<String, dynamic> answers`.

2. `RecommendationRepository.recommend()` selects engine:

   a. **`SvdRecommendationEngine`** — Thesis REQ-5.2.1 specifies Singular Value Decomposition collaborative filtering. A client-side stub (`svd_recommendation_engine.dart`) documents the intended Cloud Function architecture (8 latent factors, user–program matrix from survey + favorites) but **`enabled = false`**; production SVD would run server-side with scikit-learn/Surprise as in the SRS.

   b. **`LocalRecommendationEngine`** — Primary implementation: rule-based scoring. Survey free-text and choice answers are matched against keyword maps per college id (e.g. computing keywords → `EG-AASTMT-CIT`, maritime → `EG-AASTMT-CMTT`). Colleges receive scores; top results include confidence percentage and human-readable justification tied to matched attributes (REQ-5.2.3, REQ-5.2.4).

   c. **Optional Gemini** — When `useLiveGemini` is true in app configuration, `GeminiService` enriches or generates recommendation narratives from structured college context in `local_explore_data.dart`.

3. **`RecommendationsScreen`** displays ranked colleges (minimum five when catalog permits, REQ-5.2.2), confidence percentage, justification text, and suggested programs. User can open college detail from each card.

4. **Re-run on profile update** — submitting a revised survey triggers a new recommendation pass (REQ-5.2.5).

5. **No-match handling** — if no college scores above threshold, a message prompts the user to broaden interests (REQ-5.2.6).

Results may be persisted to `users/{uid}` for later review. The rule-based engine was chosen for explainability during defense demonstrations; SVD remains documented future work with a clear migration path.

---

## 6.6 Search, Exploration, and Comparison Tools

### 6.6.1 Search and filtering (REQ-5.3.x)

`SearchScreen` and `ExploreUniversitiesScreen` consume `ExploreRepository` streams from `aastmt_colleges` and `arab_institutions`. `SearchFilters` supports combined filters:

- Keyword search on name and description (REQ-5.3.1).

- City, tuition band, program type, language of instruction (REQ-5.3.2).

- Bilingual display using `nameEn` / `nameAr` without losing filter context when locale switches (REQ-5.3.3).

Detail pages (`CollegeDetailScreen`, `ProgramDetailScreen`, `ArabInstitutionDetailScreen`) present admissions notes, facilities, program lists, and navigation to career/financial sections (REQ-5.3.5).

Admin catalog updates write through privileged clients; `AuditLogRepository` records changes (REQ-5.3.4).

### 6.6.2 Comparison tool (REQ-5.4.x)

`CompareScreen` maintains a comparison basket:

- **Minimum 2, maximum 3** institutions or programs (REQ-5.4.1, REQ-5.4.2). Attempting to add a fourth shows a warning.

- Comparison table rows include tuition, program duration, campus location, admission requirements, and language (REQ-5.4.3).

- **`CollegeCompareFinancial`** loads `financial_estimate/main` for each selected program and aggregates tuition plus estimated yearly living cost by city (Alexandria vs Cairo constants in `financial_constants.dart`) (REQ-5.4.4).

- Numeric differences use visual emphasis (color/weight) for quick scanning (REQ-5.4.5).

Users reach compare from college/program cards or the home screen shortcut.

---

## 6.7 Career Insights, Financial Estimation, and AI Chatbot

### 6.7.1 Career prospects on program pages (REQ-5.7.x)

Each bachelor program may have a document at `career_prospects/main` with:

- **`jobTitles`** — ranked list (English/Arabic).

- **`salaryEgp`** — entry-level and mid-career min/max monthly amounts in EGP, with market scope notes.

- **`futureTrends`** — `demandLevel` (high/medium/low), optional `growthPercentAnnual`, outlook text.

- **`employmentRatePercent`** — when verified.

- **`dataStatus`** — `available` or `unavailable`.

`ProgramCareerSection` widget renders these fields on `ProgramDetailScreen`. When `dataStatus == 'unavailable'`, the UI shows the localized string **"Data Currently Unavailable"** rather than zero placeholders (REQ-5.7.4).

Data sources are documented in seed metadata (WageIndicator, Glassdoor Egypt, syndicate references for clinical programs, MCIT for digital fields) satisfying REQ-5.7.3 verified-source intent.

### 6.7.2 INSIGHTS labor-market tab

`CareerInsightsScreen` provides two tabs:

1. **Labor Market** — `CareerProgramCatalogRepository.watchPrograms()` collection-group query; filter chips for All / High / Medium / Low demand. Cards show program name, college, demand badge, salary or unavailable label. Offline fallback uses `LocalCareerDemand` map extracted from seed data.

2. **Guides** — Editorial articles from `career_insights` collection (`ContentRepository.watchCareerInsights()`).

Demand filter logic normalizes `futureTrends.demandLevel` from Firestore and falls back to bundled demand map when field is missing.

### 6.7.3 Financial estimation (REQ-5.4.4)

`ProgramFinancialEstimate` model and `ProgramFinancialRepository` read `financial_estimate/main`. `FinancialEstimateCard` on program pages shows:

- Annual tuition (EGP).

- Estimated living costs for Alexandria or Cairo (user-selectable city toggle).

- Total estimated yearly cost.

- Unavailable state when admin has not published estimates.

### 6.7.4 AI chatbot (Module 3.7, RAG design)

`ChatbotScreen` implements conversational guidance:

- **`ChatbotRepository`** builds a structured knowledge context from `LocalExploreData` (colleges, programs, career summaries) — offline-capable RAG-style grounding without a vector database in v1.

- **Optional Gemini** — live generative replies when API key configured (`app_secrets.dart`, `GeminiService`); otherwise templated/offline replies from `ChatbotReply` heuristics.

- **Persistence** — messages stored in `users/{uid}/chat_messages`.

- **Reference picker** — user can attach college/program references; bot responses include navigable chips (`chat_reference_resolver.dart`).

This fulfills the thesis chatbot objective (question answering and guidance) with a pragmatic client-side knowledge base suitable for graduation scope; full vector RAG over a Django corpus is listed as future enhancement.

---

## 6.8 Community Features, Notifications, and Administration

### 6.8.1 Reviews and Q&A (REQ-5.5.x)

**Reviews:**

- Users submit 1–5 stars plus text via `ReviewRepository.create()`.

- Initial `status: pending` (REQ-5.5.3).

- `profanity_filter.dart` rejects prohibited language client-side; server rules enforce structure (REQ-5.5.2).

- Admins approve/reject on dashboard; approved reviews appear in `ReviewsSection` with updated aggregate mean on target document (REQ-5.5.4, REQ-5.5.5).

**Q&A:**

- `QuestionRepository` accepts student questions on colleges/institutions (`status: pending`).

- Admin answers update status; `QaSection` displays approved threads.

### 6.8.2 Notifications (REQ-5.6.x)

In-app notifications use `NotificationRepository` → `users/{uid}/notifications`:

- Bell icon and `NotificationsScreen` list unread items.

- Profile settings distinguish essential vs non-essential alerts (REQ-5.6.4).

- **`DeadlineAlertService`** — on app launch, if user enabled essential alerts and has not been notified, writes one admission-deadline reminder document.

**Not yet fully implemented vs SRS:**

- Email 24 hours before deadline for favorited programs (REQ-5.6.1).

- Push notifications via FCM (REQ-5.6.2).

- Email retry queue three times (REQ-5.6.3).

These are documented as future work (Firebase Cloud Messaging + Trigger Email extension).

### 6.8.3 Administration

`AdminDashboardScreen` provides tabs for catalog oversight, including **Career Data Gaps** — programs missing `career_prospects` or marked unavailable. Admins with `uni_admin` or `system_admin` role run seed scripts or manual Firestore updates. All privileged writes intended for audit go through `AuditLogRepository`.

---

## 6.9 Internationalization, User Interface, and Offline Support

### 6.9.1 Bilingual interface and RTL (NF-3.x)

Pathify supports **English** and **Arabic**:

- Strings externalized in `app_en.arb` and `app_ar.arb` (500+ keys).

- `flutter gen-l10n` generates `AppLocalizations`.

- `pathifyLocale` `ValueNotifier` drives `MaterialApp.locale`.

- On login, `users/{uid}.locale` syncs from Firestore.

- `Directionality` wrapper in `main.dart` sets `TextDirection.rtl` for Arabic (REQ-5.3.3, NF-3.2).

### 6.9.2 User interface design

The UI follows Material Design with Pathify branding (`AppColors`, `AppDimensions`):

- Splash and welcome screens with logo and call-to-action.

- Onboarding tour (three feature pages).

- Bottom navigation shell for primary tasks.

- Cards, filter chips, expandable career trend panels, comparison tables.

- Accessibility-oriented contrast on primary buttons and readable font sizes (WCAG 2.1 AA as design target; formal audit in Chapter 7).

### 6.9.3 Offline and resilience

- **`ConnectivityService`** monitors network state.

- Firestore `StreamBuilder` error paths fall back to `DefaultContent` / `LocalExploreData`.

- INSIGHTS labor market falls back to local bachelor list with `LocalCareerDemand` filters.

- Survey and favorites sync when connectivity returns.

Full offline-first replication (SRS “essential content offline”) is partially met via bundled assets; Firestore offline persistence can be enabled in future releases.

---

## 6.10 Implementation Deviations, Deployment, and Chapter Summary

### 6.10.1 Deviations from thesis design

**Table 6.4 — Design specification vs implemented system**

| Aspect | Thesis (Ch. 4–5 / SRS) | Implemented in Pathify |
|--------|------------------------|---------------------------|
| Backend | Django REST API | Firebase (Firestore, Auth, Storage) |
| Frontend | Vue.js web SPA | Flutter (Android, iOS, Web, Windows) |
| Database | MySQL / PostgreSQL | Cloud Firestore (document DB) |
| API style | REST JSON endpoints | Firebase SDK + security rules |
| Recommendations | SVD (Surprise / scikit-learn) | Rule-based engine + Gemini option; SVD stub |
| Chatbot | Server RAG + generative API | Client knowledge base + optional Gemini |
| Notifications | Email + push (SMTP/FCM) | In-app notifications + deadline stub |
| OAuth | Google / Facebook | Email/password only (v1) |

Each deviation was accepted to deliver a demonstrable cross-platform product within the graduation schedule while preserving SRS functional intent and requirement IDs for traceability.

### 6.10.2 Deployment and development environment

**Development:**

- Flutter SDK, Android Studio / VS Code, Android emulator (API 33+ tested).

- Firebase CLI: `firebase login`, `firebase deploy --only firestore:rules,storage`.

- Gemini optional: `lib/data/app_secrets.dart` (not committed to version control).

**Deployment:**

- Firebase project **pathify-b255b** hosts production Firestore and Auth.

- Client distributed as debug/release APK or web build; no separate Django server deployment.

- Catalog seed: assign `system_admin` role, run `dev_seed_all.dart`.

**Testing entry points:**

```text
flutter test test/career_prospects_model_test.dart
flutter test test/feature_tests.dart
```

Detailed test results appear in Chapter 7.

### 6.10.3 Chapter summary

Chapter 6 presented the complete implementation of Pathify as a Flutter and Firebase application. The presentation tier delivers bilingual search, comparison, profiling, recommendations, career insights, financial estimates, reviews, Q&A, notifications, and an AI-assisted chatbot. The data tier models universities, programs, career prospects, and user-generated content in Firestore with strict security rules and admin audit support. The recommendation engine implements explainable rule-based matching with a documented path to SRS-mandated SVD via Cloud Functions. Known gaps—email/push notifications, OAuth, and production SVD—are scoped as future work.

**Key implementation outcomes:**

1. Cross-platform Flutter client with 25+ screens and declarative routing.

2. Firestore catalog for AASTMT colleges, Arab institutions, and nested program career/financial data.

3. Multi-step survey with resume and recommendation pipeline (REQ-5.1.x, REQ-5.2.x).

4. Compare tool for 2–3 items with financial row (REQ-5.4.x).

5. Career insights with verified-source salary bands and demand filters (REQ-5.7.x).

6. Moderated reviews and Q&A (REQ-5.5.x).

7. English/Arabic localization with RTL layout (NF-3.x).

8. Documented deviations from Django/Vue design with equivalent functionality.

Chapter 7 describes verification and validation of these implementations against the test plan in Appendix B.

---

*End of Chapter 6*
