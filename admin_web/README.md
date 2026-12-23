# SAWT Admin (Flutter Web)

Separate project from the mobile app (decision D4). Access is gated by the `admin` role in `user_roles`, and every write goes through database RPCs that check the role again.

Run locally:
```
cd admin_web
flutter create --platforms=web --org com.sawt --project-name sawt_admin .
flutter pub get
flutter run -d chrome --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
```

Pages: overview counts, review queue (approve, reject with reason, audio preview), users (suspend, track limit override, verified badge), categories, settings (free track limit, upload size), reports, audit log.

Never add the service role key here. Admin reads use the signed-in admin's token, so RLS applies.
