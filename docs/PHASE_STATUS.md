# Phase Status

| Phase | Status | Notes |
|-------|--------|-------|
| 0 Decisions | Done | See DECISIONS.md. README description corrected. |
| 1 Foundation | Source written, not compiled | Flutter SDK and pub.dev were not reachable from the build environment. Run `flutter create` and `flutter pub get` locally, then `flutter analyze` and `flutter test`. |
| 2 Database and RLS | Not started | |
| 3 Audio and R2 | Not started | |
| 4 Discovery and interactions | Not started | |
| 5 Admin web (Flutter Web, separate project) | Not started | |
| 6 Moderation, notifications, analytics | Not started | |
| 7 Testing and deployment | Not started | |

Phase 1 remaining work: Supabase Auth wiring for login and registration, email verification and password recovery, the Arabic font choice (Cairo or Tajawal), and the Android and iOS folders from `flutter create`.
