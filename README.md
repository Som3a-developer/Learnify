<p align="center"><img src="assets/header.svg" alt="Learnify" width="100%"></p>

Learnify is a Flutter app where users sign in, browse courses by category and enroll by scanning a QR code. Admins get extra screens to add courses, manage users and generate QR codes.

## What is implemented

| Area | What the code does |
|------|--------------------|
| Auth | Firebase email and password sign up, email verification (with resend), Google sign-in, sign out, account deletion with re-authentication |
| Profile | First-login profile step, edit profile, change password |
| Courses | Home, categories, popular courses, course details, save courses for later |
| Enrollment | Scan a QR code with the camera, then call an `enroll_with_qr` function on the backend |
| Admin | Add courses, list users, see a user's enrolled courses, generate batches of QR codes and export them as a PDF |
| Languages | Arabic and English (87 localized strings), switchable in the app |
| Notifications | Firebase Cloud Messaging with a local notifications list |
| Offline | Hive boxes cache the user, courses, enrolled and saved courses |

## How it is built

- **State:** Bloc/Cubit per feature (`login`, `home`, `courses`, `profile`, `admin`, `language`), provided with `MultiBlocProvider` in `main.dart`.
- **Data:** a Dio client sends REST calls to a Supabase-style API; user records are also written to Firestore.
- **Navigation:** GetX.

```
lib/
├── auth/            login, sign up, profile step, email verification
├── home/            home screen and cubit
├── courses/         categories, popular, details, cubit
├── admin/           add courses, users, enrollments, cubit
├── edit_profile/    profile and password
├── firebase/        auth helper, notifications
├── Helpers/         dio_helper, hive_helper
├── qr_code/ widgets/qr_viewer.dart
├── l10n/            app_ar.arb, app_en.arb
└── language_cubit/
```

## Run it

```bash
flutter pub get
flutter run
```

You need your own Firebase project configuration and a file at `assets/env/.env` with `DATA_URL` and `SUPABASE_KEY` for the backend.

## Status

A student project. I have not published it, and I have not written automated tests for it.
