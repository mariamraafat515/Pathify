# Pathify — local setup

## Prerequisites

- Flutter SDK (project uses Dart `^3.0.0`)
- Android emulator or device
- [Firebase CLI](https://firebase.google.com/docs/cli) logged in (`firebase login`)
- Firebase project: **pathify-b255b** (see `firebase.json`)

## Gemini AI (recommendations + chatbot)

| Method | App Check? | Prepay wallet? | How you pay |
|--------|------------|------------------|-------------|
| **A. Direct API key in app** (default config) | **No** | Often yes for paid tier; free tier may work | AI Studio / Gemini Developer API |
| **B. Vertex in app** (`firebase_ai`) | **Yes** | No (Blaze pay-as-you-go) | GCP monthly bill |
| **C. Local Pathify data** | No | No | Free |

**Firebase Blaze does not remove AI Studio “prepaid credits”** for method A. Blaze and AI Studio billing are separate.

### A — Gemini API in the app without App Check (your choice)

1. In [Google AI Studio → API keys](https://aistudio.google.com/apikey), create a key on your project.
2. In `lib/data/app_secrets.dart`:

   ```dart
   static const String geminiApiKey = 'YOUR_KEY';
   static const bool useFirebaseVertexAi = false;  // no App Check
   static const bool useLiveGemini = true;
   ```

3. Hot restart (`R`).
4. Test in PowerShell (must return text, not 429):

   ```powershell
   $body = '{"contents":[{"parts":[{"text":"Say OK"}]}]}'
   Invoke-RestMethod -Uri "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent" `
     -Method POST -ContentType "application/json" `
     -Headers @{"X-goog-api-key"="YOUR_KEY"} -Body $body
   ```

- If you see **429 prepayment credits depleted**: Google requires a **prepaid top-up** on that AI Studio billing path, **or** use the **free tier** on a new/eligible project (limited requests). Blaze alone does not fix 429 on this API.
- If the curl test works, the app chatbot and recommendations will use live Gemini.

### B — Vertex + Blaze without prepay wallet (needs App Check)

Use only if you register App Check (see previous steps). Set `useFirebaseVertexAi = true`, `useLiveGemini = false`.

### C — No Google API

Set `useLiveGemini = false` and `geminiApiKey = ''`. Survey-based recommendations + knowledge chatbot still work.

### Test in app

Survey → recommendations; Home → chatbot.

Never commit `app_secrets.dart` or paste your key into this file.

## Firebase Storage (profile photos)

### Console

1. Firebase Console → **Storage** → Get started (project **pathify-b255b**).
2. You may start in **test mode** (open read/write for ~30 days). Test mode rules **expire**; do not rely on them long term.

### App path

Uploaded avatars use:

```text
profile_images/{uid}/avatar.jpg
```

Used on **sign-up** and **Profile → Edit profile** (gallery/camera). Files update Firebase Auth `photoURL` and `users/{uid}.photoURL` in Firestore.

### Deploy security rules (recommended)

Project rules live in `storage.rules` (referenced from `firebase.json`). Deploy:

```bash
firebase deploy --only storage --project pathify-b255b
```

After deploy, production rules apply (authenticated users write only their own `profile_images/{uid}/avatar.jpg`, max 5 MB, image content types; reads are public for avatar URLs).

**Leaving test mode:** In Console → Storage → Rules, either paste the same logic as `storage.rules` or rely on deployed rules from the CLI. Remove wide-open test rules before they expire.

## Firestore seeding

Firestore should already be seeded for explore content, feedbacks, and survey definitions. Re-seed on an emulator if needed:

```bash
# All collections (universities, internships, insights, stories, colleges, institutions, career_prospects)
flutter run -t lib/dev_seed_all.dart -d emulator-5554 --no-hot
```

Enable **Anonymous** sign-in in Firebase Console → Authentication (the seed script signs in anonymously before writing).

```bash
# Career + financial subcollections only
flutter run -t lib/dev_seed_career_prospects.dart -d emulator-5554 --no-hot

# Individual seeds (optional)
flutter run -t lib/dev_seed_feedbacks.dart -d emulator-5554
flutter run -t lib/dev_seed_survey.dart -d emulator-5554
```

The seed scripts print the auth **UID**. Create or update `users/{uid}` with `role: system_admin` **before** running seeds, or writes to catalog subcollections will be denied by security rules.

Deploy Firestore rules/indexes when you change them:

```bash
firebase deploy --only firestore --project pathify-b255b
```

## Run the app

```bash
flutter pub get
flutter run -d emulator-5554
```

Replace `emulator-5554` with your device id from `flutter devices`.

## Admin role (required for seeding & moderation)

After Phase 1 RBAC, catalog writes and dev seeds require an admin role:

1. Firebase Console → Firestore → `users/{your-uid}` → add field `role`: `system_admin` (or `uni_admin`).
2. Deploy rules: `firebase deploy --only firestore --project pathify-b255b`
3. Run seeds: `flutter run -t lib/dev_seed_all.dart -d emulator-5554 --no-hot`

Students default to `role: student` on sign-up. Use the in-app **Admin Dashboard** (`/admin`) to approve reviews, answer Q&A, and review career data gaps (postgrad programs marked unavailable).

## Career insights data

See `docs/CAREER_INSIGHTS_DATA.md` for salary sources, tuition bands, and refresh cadence. After seeding, verify a bachelor program on a college detail page and the **Labor Market** tab under Insights.

## Notifications (in-app)

User notifications live at `users/{uid}/notifications`. The app writes notifications when reviews are approved/rejected and when admins answer questions. Optional FCM push requires additional Firebase Console setup (not included).

## Optional hardening

- **Rotate Gemini API key** if it was ever exposed; update `app_secrets.dart` only.
- **Firestore rules:** Review `firestore.rules` before production (user data, read-only catalog collections).
- **Storage:** Keep `storage.rules` deployed; do not use test mode in production.
