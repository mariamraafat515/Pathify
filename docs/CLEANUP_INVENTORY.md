# Project cleanup inventory (removed)

Items below were **not referenced** by the running app or were **superseded** by other files. Removed to reduce duplication and repo noise.

## 1. Dead Dart code (never imported)

| Path | Reason |
|------|--------|
| `lib/data/seed_service.dart` | Legacy in-app seeder; duplicate of `LocalExploreData` + `dev_seed_all.dart` |
| `lib/widgets/top_blob_painter.dart` | Re-export stub; `blob_header.dart` is the only implementation |
| `lib/widgets/rounded_field.dart` | Re-export stub; use `form_widgets.dart` |
| `lib/widgets/primary_button.dart` | Re-export stub; use `form_widgets.dart` |
| `lib/utils/index.dart` | Unused barrel; screens import `validators.dart` directly |

## 2. Superseded dev seed entrypoints

| Path | Reason |
|------|--------|
| `lib/dev_seed_aastmt.dart` | Covered by `lib/dev_seed_all.dart` |
| `lib/dev_seed_arab_institutions.dart` | Covered by `lib/dev_seed_all.dart` |
| `tool/seed_feedbacks.dart` | Stub only; use `lib/dev_seed_feedbacks.dart` |

**Kept:** `dev_seed_all.dart`, `dev_seed_career_prospects.dart`, `dev_seed_feedbacks.dart`, `dev_seed_survey.dart`

## 3. Unused assets

| Path | Reason |
|------|--------|
| `assets/data/aastmt_faculties.json` | Not loaded anywhere (colleges use `local_explore_data.dart` / Firestore) |
| `assets/images/logo1.png` | Not referenced in `pubspec.yaml` or Dart code |

## 4. Editor / research artifacts (not app runtime)

| Path | Reason |
|------|--------|
| `.claude/settings.local.json` | Local IDE/agent settings |
| `Dataset/compass_artifact_*.md` | One-off research export, not used by Flutter |

## 5. Dead UI code removed in place

| Location | Reason |
|----------|--------|
| `ProgramCareerSection.show` + bottom sheet in `program_career_section.dart` | Replaced by `/college/:id/program/:pid` route (`ProgramCareerPage`) |

## Kept on purpose (not “unused”)

- `Dataset/EG-AASTMT.json` — source/reference dataset for AASTMT programs
- `Graduation_Project_pathify__CCIT  (2).pdf` / `.docx` — thesis documentation
- `memory.md` — SRS/thesis traceability for development
- `build/` — local Flutter output (gitignored, not committed)
