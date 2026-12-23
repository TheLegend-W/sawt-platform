# Phase Status

Branch: `phase-0-1-foundation`. Nothing below has been compiled, run, or applied to a live project. Each phase lists what has to run before it can be called done.

| Phase | Status | Source written | Must run before "done" |
|-------|--------|----------------|------------------------|
| 0 Decisions | Done | DECISIONS.md, README | none |
| 1 Foundation | Source written | Router, theme, Arabic-first i18n, login and register wired to Supabase, validators | `flutter create` for android and ios, `flutter pub get`, `flutter analyze`, `flutter test` |
| 2 Database and RLS | Source written | Migrations 0001 to 0003, RLS, column grants, admin RPCs | `supabase db push`; `supabase/tests/limits_test.sql` in a local transaction |
| 3 Audio and R2 | Source written | Four Edge Functions, SigV4 presigning | Deploy; upload, playback and delete against a real R2 bucket |
| 4 Discovery and interactions | Source written | Feed with pagination and search, recent and popular sort, track detail with player, like, save, comments, report, follow, block, singer profile | Run the app against a backend; test RLS visibility with two accounts; widget tests for feed and detail |
| 5 Admin web | Source written | Separate Flutter Web project, auth gate, 7 sections, Arabic and English | Run `flutter run -d chrome`; verify each admin action against the RPCs; confirm a non-admin is refused at both UI and RLS |
| 6 Moderation, notifications, analytics | Source written | Queue, admin_actions, notification triggers, in-app notifications screen with unread badge, reports and audit pages, admin analytics (migration 0004 `admin_stats`) | Push notifications not started; analytics are simple counts, no charts |
| 7 Testing and deployment | Not done | Unit tests for query and validation helpers; SQL limit test | Widget and integration tests; CI; magic-byte audio validation; rate limiting; deployment runbook |

## Known gaps, not hidden
- Audio files are only checked by declared MIME type, size and HEAD length. Content is not inspected.
- No rate limiting on upload, comment or report endpoints.
- Feed pagination uses offset, not keyset. Fine for early volume, to revisit.
- "Featured singers", "recommended singers" and "new talents" ranking are not implemented. Feed ranking is recent or likes only.
- Background audio playback is not configured yet (needs audio session setup per platform).
- Password recovery screens are not written.
- Notifications list screen in the app is not written.
- Admin web has no featured-singers control; the schema has no field for it yet.
- The count API calls in the admin app (`count(CountOption.exact)`) and `isFilter` need checking against the supabase_flutter version actually resolved.
- `intl: any` in the mobile pubspec must be pinned to whatever `flutter_localizations` requires.

## Tests status
- Pure-logic Dart tests (query sanitizing, UUID filter, email/username/password validators): written, not executed here.
- SQL limit and duplicate test: written, not executed here.
- No widget or integration tests yet.
