# SAWT Backend (Supabase)

Status: schema, RLS and Edge Functions are written but NOT yet applied or tested against a live project. Running them requires a Supabase project and a Cloudflare R2 bucket.

## Layout
- `migrations/0001_core_schema.sql` tables, enums, limits, counters, notifications, triggers
- `migrations/0002_rls_and_admin_functions.sql` RLS, column grants, admin RPCs
- `functions/_shared/` shared helpers and R2 SigV4 presigning
- `functions/audio-upload-authorize` create track + presigned PUT
- `functions/audio-complete-upload` verify object in R2, submit for review
- `functions/audio-playback-url` visibility-checked presigned GET
- `functions/audio-delete-track` delete unpublished track from R2 and DB

## Apply
```
supabase link --project-ref YOUR_REF
supabase db push
supabase secrets set R2_ACCOUNT_ID=... R2_ACCESS_KEY_ID=... R2_SECRET_ACCESS_KEY=... R2_BUCKET=sawt-private-audio
supabase functions deploy audio-upload-authorize
supabase functions deploy audio-complete-upload
supabase functions deploy audio-playback-url
supabase functions deploy audio-delete-track
```
`SUPABASE_URL`, `SUPABASE_ANON_KEY` and `SUPABASE_SERVICE_ROLE_KEY` are provided to Edge Functions automatically.

## Rules to keep
- Never put the service role key or R2 credentials in the mobile app or the admin web app.
- Any future migration must re-check grants. Migration 0002 revokes all table access from `anon` and `authenticated`, and each new table needs explicit grants and policies.
- Trigger functions and admin RPCs are SECURITY DEFINER. Each admin RPC checks `is_admin()` itself.

## Known gaps (tracked in docs/PHASE_STATUS.md)
- Magic-byte validation of uploaded audio is not implemented yet. Only declared MIME type, size and HEAD length are checked.
- Admins approve through `admin_review_track`. There is no admin UI yet.
- Rate limiting on upload and comment endpoints is not implemented.
