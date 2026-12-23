# SAWT | صوت - Mobile App (Flutter)

Status: phase 1 source skeleton. Native `android/` and `ios/` folders are not generated yet (see setup).

## Setup on a machine with Flutter installed
```
cd mobile_app
flutter create --platforms=android,ios --org com.sawt --project-name sawt .
flutter pub get
flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
```
`flutter create .` keeps existing files in `lib/`, `test/` and `pubspec.yaml`. Review `git diff` after running it.

## Structure
- `lib/app` app root, router, localization wiring
- `lib/core` config (public values only), theme tokens, locale controller
- `lib/features` screens grouped by feature
- `lib/l10n` Arabic and English strings (Arabic is default)
