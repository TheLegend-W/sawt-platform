# Architecture and Scope Decisions

Status: approved by the project owner.

| # | Decision |
|---|----------|
| D1 | `sawt-platform` is the single main repository for SAWT | 
| D2 | The `KKing-of-the-game` repository is excluded. It is a gaming project with subscription tiers, React, Express and Lerna, and is not used as a reference for SAWT. |
| D3 | From `KKing-of-the-game`, only the visual identity (colors and typefaces) is carried over. Gaming tiers, challenges and subscription content are not. |
| D4 | The admin dashboard is a separate Flutter Web project in its own directory, not inside the mobile app. |
| D5 | The mobile app is Flutter for Android first, with iOS prepared. |
| D6 | Backend is Supabase (Postgres, Auth, RLS, Edge Functions). Audio is stored in private Cloudflare R2 buckets, accessed only through backend-issued signed URLs. |
| D7 | Free tier: 5 published audio works per singer by default. The limit is stored in `platform_settings` and can be overridden per singer by an administrator. It is enforced in the database, not only in the app. |
| D8 | Recordings are reviewed and approved manually in version 1. |
| D9 | No paid membership or paid verification in version 1. |
| D10 | Languages: Arabic (default) and English, with full RTL and LTR support. |
