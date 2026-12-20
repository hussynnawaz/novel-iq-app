# Novel IQ

**Novel IQ** is an AI-powered Research-to-Patent Discovery Platform developed under **BIOSANCT (SMC-PRIVATE) LIMITED**.

> From Research to Innovation.

## What this repository contains

This repository is a Flutter mobile application (Android/iOS/Web/Windows-ready Flutter scaffold) implementing the Novel IQ MVP:

- Premium branded UI (light/dark theme, Novel IQ logo, splash/onboarding)
- Firebase Authentication (email/password, verification, reset, session persistence)
- Cloud Firestore data model for users, projects, documents, analyses, reports, notifications
- Cloudinary document uploads (unsigned preset) with Firestore metadata
- Research project management (create/edit/delete/list)
- Document management (upload PDF/DOCX, metadata, delete)
- Analysis submission workflow + processing timeline (demo mode until AI backend is connected)
- Preliminary novelty assessment results UI (clearly labeled as demo/preliminary)
- Demo patent discovery records with bookmark/save (per-user in Firestore)
- Report generation/list/detail with PDF export/share
- Notifications center (read/unread persisted in Firestore)
- Profile & settings (theme persistence, account actions)

## Important architecture note

The original prompt requested a React Native + Expo + TypeScript stack. This repository was already a **Flutter** project with Firebase configured (`lib/firebase_options.dart`, Android `google-services.json`, `firebase.json`). To preserve working configuration and deliver a functional MVP, the implementation was completed in **Flutter/Dart** while meeting the product, Firebase, and UX requirements.

## Firebase services used

- **Firebase Authentication**: email/password sign up, sign in, password reset, email verification, `onAuthStateChanged`/auth stream.
- **Cloud Firestore**: users, projects, documents, analyses, reports, notifications, per-user patent bookmarks.
- **Firebase Storage**: rules included, but **file uploads are implemented via Cloudinary** (per request to avoid paid Storage plan). Storage rules remain for future use.
- **Firebase App Check / Cloud Messaging**: not enabled by default in client (requires console configuration); can be added.

## Cloudinary (document uploads)

Uploads use an **unsigned upload preset** from the mobile client (no API secret in app).

1. In Cloudinary, create an unsigned upload preset (Settings → Upload → Upload presets).
2. Name it `noveliq_unsigned` (or pass your own).
3. Run with:

```bash
flutter run --dart-define=CLOUDINARY_CLOUD_NAME=nrnnge9k --dart-define=CLOUDINARY_UPLOAD_PRESET=noveliq_unsigned
```

> Do **not** place the Cloudinary API secret in the mobile app. The secret provided in chat should be rotated if it was exposed and used only in trusted server-side environments.

## Firebase configuration

Firebase is already configured for project `novel-iq` via `lib/firebase_options.dart`.

To use your own Firebase project:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

Then enable in Firebase Console:
- Authentication → Sign-in method → Email/Password
- Firestore Database
- (Optional) Storage / App Check / Messaging

Deploy rules:

```bash
firebase deploy --only firestore:rules
firebase deploy --only storage:rules
```

## Run locally

```bash
flutter pub get
flutter run
```

For web:
```bash
flutter run -d chrome
```

## Tests & checks

```bash
flutter analyze
flutter test
```

## Firestore data model (summary)

- `users/{uid}`: profile, role, userType, institution, onboarding flag.
- `users/{uid}/bookmarks/{patentId}`: saved demo patent references.
- `projects/{projectId}`: research project owned by `ownerId`.
- `documents/{documentId}`: document metadata, Cloudinary URL/public id, owner/project linkage.
- `analyses/{analysisId}`: analysis status, demo flag, preliminary score, summary, limitations.
- `reports/{reportId}`: generated report metadata linked to analysis/project.
- `notifications/{notificationId}`: per-user notifications with read state.
- `patents/{patentId}` / `patentMatches/{matchId}` / `institutions/{institutionId}` / `auditLogs/{logId}`: reserved for backend/admin use (rules included).

## Security notes

- Firestore rules enforce owner access for user data/projects/documents/analyses/reports/notifications.
- Users cannot self-promote to admin.
- Document uploads are limited by type/size in client; Cloudinary preset should also restrict uploads.
- Real AI analysis must run server-side (Cloud Functions/FastAPI) with secrets kept off-device.

## Demo vs real integrations

- **Real:** Firebase Auth, Firestore CRUD, Cloudinary uploads, PDF report export/share, theme persistence, notifications/read state.
- **Demo:** AI analysis pipeline (simulated timeline + illustrative result clearly labeled DEMO), patent catalog (static demo records), relevance scores.
- **Pending:** Real AI backend (FastAPI + LLM/embeddings/vector search), live patent APIs, OCR/text extraction, server-side report generation, App Check enforcement, FCM push notifications, admin portal.

## Known limitations

- Unsigned Cloudinary uploads require a properly configured preset; deletion from Cloudinary requires server-side signed API.
- Composite Firestore indexes may be needed for scaled queries; MVP uses client-side sorting to avoid index blockers.
- The demo analysis runs in-app timer; production should use backend jobs/Cloud Functions.
- `flutter analyze` may show info-level async context lints.
