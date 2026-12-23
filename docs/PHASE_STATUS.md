# Phase Status

Last update: phases 2 and 3 backend source written on branch `phase-0-1-foundation`. Nothing here has been applied to a live Supabase project, compiled, or tested.

| Phase | Status | What is done | What is missing |
|-------|--------|--------------|-----------------|
| 0 Decisions | Done | DECISIONS.md, README corrected | none |
| 1 Foundation (Flutter) | Source written, not compiled | Router, theme, Arabic-first i18n with RTL/LTR, placeholder screens, env config | `flutter create` for android/ios; `pub get` and `analyze` not run; Supabase Auth wiring for login/register; email verification and password recovery screens; Arabic font |
| 2 Database and RLS | Source written, not applied | Full schema from spec section 12, free limit (5, per-singer override) enforced in DB, duplicate protection, counters, notifications, RLS, column grants, admin RPCs | `supabase db push` not run; no pgTAP tests; seed categories are placeholders to review |
| 3 Audio and R2 | Source written, not deployed | Presigned upload/GET/HEAD/DELETE for R2, upload authorization, size/type/hash checks, playback behind RLS, delete for unpublished | Magic-byte validation; live R2 test; rate limiting; the mobile recording and upload UI |
| 4 Discovery and interactions | Not started (UI) | Database side ready (likes, comments, replies, follows, saves, blocks, reports) | Flutter screens, feed pagination, search, the "new talents" ranking |
| 5 Admin web (Flutter Web, separate project) | Not started | Admin RPCs ready | Whole project |
| 6 Moderation, notifications, analytics | Partly on backend | Queue, admin_actions, notifications written by triggers | Admin UI, in-app notifications screen, analytics views |
| 7 Testing and deployment | Not started | | Tests for limit, RLS and R2 signing; CI; deployment docs |

## Decisions to confirm before deployment
- Seed categories in 0001 are a starting list and should be reviewed.
- R2 bucket name is set in secrets as `sawt-private-audio` in the README example.
