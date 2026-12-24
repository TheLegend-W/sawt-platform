# تشغيل المشروع محليًا

**أسرع طريقة:** شغّل السكريبت ده مرة واحدة من جذر المستودع، وابعت ملف `verify-log.txt` الناتج:

```powershell
powershell -ExecutionPolicy Bypass -File scripts\verify-setup.ps1
```

الباقي من الملف ده للمرجع لو احتجت تشغّل خطوة بخطوة.

هذا الملف يجمع كل الأوامر بالترتيب. نفّذها من جذر المستودع بعد دمج الفرع.

## 1. قاعدة البيانات

```bash
cd supabase
supabase link --project-ref <PROJECT_REF>
supabase db push
```

اختبار الحد والتكرار (على قاعدة محلية فقط، داخل معاملة تُلغى):

```bash
supabase start
psql "$(supabase status -o env | grep DB_URL | cut -d= -f2- | tr -d '\"')" -v ON_ERROR_STOP=1 \
  -c "begin;" -f tests/limits_test.sql -c "rollback;"
```

ويفترض ظهور الرسالة `limits_test: all checks passed`.

## 2. تطبيق الموبايل

```bash
cd mobile_app
flutter create --platforms=android,ios --org com.sawt --project-name sawt .
flutter pub get
flutter analyze
flutter test
flutter run --dart-define=SUPABASE_URL=https://<ref>.supabase.co --dart-define=SUPABASE_ANON_KEY=<anon-key>
```

ملاحظات:
- `flutter pub get` يولّد `lib/l10n/app_localizations.dart` من ملفات `.arb`. ده متوقع، ومش مفروض يتعمل commit.
- `flutter create .` ما بيكتبش فوق `lib/` أو `test/` الموجودين. بعده راجع `git diff`.

## 3. لوحة الإدارة

```bash
cd admin_web
flutter create --platforms=web --org com.sawt --project-name sawt_admin .
flutter pub get
flutter analyze
flutter test
flutter run -d chrome --dart-define=SUPABASE_URL=https://<ref>.supabase.co --dart-define=SUPABASE_ANON_KEY=<anon-key>
```

لازم يكون عندك حساب بدور admin. ده بيتعمل بإضافة صف في جدول `user_roles` من SQL Editor بعد ما المستخدم يسجّل:

```sql
insert into public.user_roles (user_id, role)
values ('<user-uuid>', 'admin');
```

## 4. الدوال (Edge Functions)

```bash
supabase secrets set R2_ACCOUNT_ID=... R2_ACCESS_KEY_ID=... R2_SECRET_ACCESS_KEY=... R2_BUCKET=sawt-private-audio
supabase functions deploy audio-upload-authorize
supabase functions deploy audio-complete-upload
supabase functions deploy audio-playback-url
supabase functions deploy audio-delete-track
```

## 5. ترتيب الاختبار اليدوي

1. سجّل حساب مطرب (نوع المستخدم: مطرب) وحساب مستمع.
2. المطرب يضيف ملف الملكية ويرفع تسجيلًا. في جدول `audio_tracks` المفروض الحالة `pending_review`.
3. المدير يدخل لوحة الإدارة، ويعتمد التسجيل.
4. المستمع يفتح الاكتشاف ويشوف التسجيل، ويشغّله، ويعمل إعجاب، ويعلّق.
5. المستمع ما يشوفش أي تسجيل لسه ما اتعتمدش (جرّب عن طريق بحث مباشر).
6. حساب عادي (غير admin) يفتح لوحة الإدارة ويتم رفضه.

## أخطاء شائعة

- `supabase db push` يفشل برسالة عن أعمدة في `auth.users`: ابعت النص كامل، ده بيعتمد على إصدار Supabase.
- `flutter pub get` يعطي تعارض في `intl`: ابعت النص، وهنثبّت الإصدار المتوافق.
- `count(CountOption.exact)` أو `isFilter` مش موجودين: ده يعني إصدار `supabase_flutter` مختلف، ابعت الإصدار اللي اتحل في `pubspec.lock`.
