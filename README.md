# Pathify

Flutter + Firebase decision-support app for Egyptian high-school students (AASTMT / Alexandria focus). Graduation project — CCIT, AASTMT Alexandria 2026.

## Features

- Explore AASTMT colleges, Arab institutions, internships, and community stories
- Survey-based recommendations (rule-based + optional Gemini; SVD stub documented)
- Side-by-side college comparison with per-program financial estimates
- Per-program **Future Career Prospects** (salaries, demand, sources) — REQ-5.7.x
- Reviews, Q&A, admin moderation, in-app notifications
- Arabic / English with RTL support

## Quick start

See **[SETUP.md](SETUP.md)** for Firebase, Gemini, seeding, and admin role steps.

```bash
flutter pub get
flutter run -d <deviceId>
```

## Docs

| File | Purpose |
|------|---------|
| [SETUP.md](SETUP.md) | Firebase project, seeds, deploy commands |
| [IMPLEMENTATION.md](IMPLEMENTATION.md) | Thesis SRS vs Flutter/Firebase mapping |
| [docs/CAREER_INSIGHTS_DATA.md](docs/CAREER_INSIGHTS_DATA.md) | Salary/tuition sources and REQ traceability |
| [memory.md](memory.md) | Condensed thesis specification |

## Seed Firestore (admin required)

```bash
firebase use pathify-b255b
firebase deploy --only firestore --project pathify-b255b
flutter run -t lib/dev_seed_all.dart -d <deviceId> --no-hot
```

Assign `role: system_admin` to `users/{seed-auth-uid}` in Firestore before seeding (script prints the UID).

## Tests

```bash
flutter test
```

## Stack

Flutter · Firebase Auth · Cloud Firestore · Firebase Storage · optional Gemini API

**Thesis note:** The PDF specifies Django + Vue + SVD; this repo implements the same requirements on Flutter/Firebase — see `IMPLEMENTATION.md`.
