# sawt-platform
Singing talent discovery platform – Arabic & English.

Note: AI is not used to evaluate singing talent in version 1 (see section 10 below).
# SAWT | صوت
## COMPLETE APPLICATION DEVELOPMENT MASTER PROMPT

You are a Senior Flutter Developer, Full-Stack Engineer, UI/UX Designer, Database Architect, and Product Engineer.

Your mission is to design and develop a complete production-ready music talent discovery platform called:

SAWT | صوت

Tagline:
A PLATFORM FOR DISCOVERING AND PROMOTING SINGING TALENTS.

Arabic slogan:
منبر ومنارة للمواهب الغنائية.

The application must be a professional digital platform connecting singers, music producers, listeners, and talent scouts.

Do not build a simple audio player or social media clone. Build a dedicated singing talent discovery ecosystem.

# 1. PROJECT OBJECTIVES

SAWT aims to:
- Discover new singing talents.
- Give unknown singers an opportunity to showcase their voices.
- Allow singers to upload original vocal recordings.
- Enable listeners to discover new voices.
- Help producers discover promising singers.
- Create a structured talent discovery community.
- Provide singers with performance statistics.
- Build opportunities for future professional collaborations.

# 2. PLATFORMS AND TECHNOLOGIES

Primary application:
- Flutter.
- Android first.
- Architecture ready for iOS.

Backend:
- Supabase.
- PostgreSQL.
- Supabase Authentication.
- Row Level Security (RLS).

Audio storage:
- Cloudflare R2.
- Private audio storage.
- Secure signed URLs.
- No public exposure of original audio files.

Administration:
- Separate Web Admin Dashboard.
- Responsive browser interface.
- Secure administrator access.
- Independent from the Flutter mobile application.

Languages:
- Arabic.
- English.
- Full RTL and LTR support.

Important:
Keep the mobile application in Flutter. Do not silently replace it with React or a web-only application.

If the development environment cannot directly generate Flutter projects, clearly identify the limitation and generate the complete Flutter source architecture separately from any web preview.

# 3. USER TYPES

Create four main user types:

A. Singer:
- Register an account.
- Create a singer profile.
- Upload vocal recordings.
- Record audio within the application.
- Manage uploaded works.
- View engagement statistics.
- Receive likes and comments.
- Follow other singers.
- Track profile performance.

B. Listener:
- Discover singers.
- Listen to audio recordings.
- Like recordings.
- Comment on recordings.
- Follow singers.
- Share profiles and recordings.
- Save favorite performances.

C. Music Producer:
- Discover new talents.
- Search singer profiles.
- Listen to public performances.
- Save promising singers.
- Contact singers through authorized communication features.
- Submit collaboration inquiries.

D. Administrator:
- Manage users.
- Review recordings.
- Approve or reject submissions.
- Manage reports and complaints.
- Manage categories.
- Manage platform settings.
- View analytics.
- Suspend accounts when necessary.

# 4. REGISTRATION AND AUTHENTICATION

Create a simple and secure registration process.

Registration fields:
- Full name.
- Username.
- Email.
- Password.
- Country.
- Profile image.
- User type.

Authentication:
- Email and password.
- Email verification.
- Password recovery.
- Secure sessions.
- Profile editing.

Do not request unnecessary personal information.

# 5. SINGER PROFILE

Each singer must have a professional profile containing:

- Profile picture.
- Artist name.
- Username.
- Short biography.
- Country.
- Musical genres.
- Vocal style.
- Number of followers.
- Number of published recordings.
- Total plays.
- Verified status.
- Public audio portfolio.

Create an attractive artist profile with a premium black and gold identity.

# 6. AUDIO RECORDING AND UPLOAD

This is a core feature of SAWT.

Allow singers to:
- Record audio using the phone microphone.
- Upload existing audio files.
- Preview recordings before submission.
- Play and pause recordings.
- Delete unpublished recordings.
- Add a title and description.
- Select musical category.
- Select language.
- Add optional tags.

Supported audio formats:
- MP3.
- WAV.
- M4A.
- AAC where supported.

Implement:
- Upload progress.
- Audio validation.
- File size limits configurable by administrator.
- Secure private storage.
- Audio processing status.
- Error recovery.
- Duplicate upload protection.

Free account limitation:
Each singer can publish up to 5 audio works by default.

The administrator must be able to change this limit globally or for an individual singer.

Do not introduce paid verification or mandatory paid membership in Version 1.

# 7. AUDIO PLAYER

Build a professional audio player.

Features:
- Play and pause.
- Seek and timeline.
- Duration display.
- Track title.
- Singer name.
- Artist image.
- Like button.
- Comment button.
- Share button.
- Playback progress.

The player should support background playback where technically supported.

Only public and approved recordings can appear in public discovery feeds.

# 8. DISCOVERY AND HOME SCREEN

Create an engaging home page containing:

- Featured singers.
- Recently published recordings.
- Most popular performances.
- New talents.
- Recommended singers.
- Musical categories.
- Trending recordings.

Add search and filtering by:
- Singer name.
- Username.
- Musical genre.
- Country.
- Vocal style.

Avoid ranking singers exclusively by popularity. Give new talents a fair discovery opportunity.

# 9. INTERACTION AND COMMUNITY

Implement:
- Likes.
- Comments.
- Replies.
- Followers and following.
- Saved recordings.
- Sharing.
- Report inappropriate content.
- Block users.

Include basic content moderation and anti-spam protections.

# 10. TALENT DISCOVERY AND EVALUATION

Create an organized talent discovery system.

Each recording should support:
- Total plays.
- Likes.
- Comments.
- Publication date.
- Category.
- Review status.

Create a discovery section for producers and talent scouts.

Important:
Do not claim that AI can objectively determine singing talent or vocal quality without a validated evaluation model.

The first version should prioritize human discovery, listening, and administrator review.

# 11. ADMINISTRATION WEB DASHBOARD

Create a completely separate administration dashboard.

Admin sections:

1. Overview Dashboard.
2. User Management.
3. Singer Management.
4. Audio Submissions.
5. Recording Moderation.
6. Categories Management.
7. Reports and Complaints.
8. Platform Settings.
9. Statistics and Analytics.
10. Audit Logs.

Administrator capabilities:
- Approve recordings.
- Reject recordings with a reason.
- Hide public recordings.
- Suspend accounts.
- Change upload limits.
- Manage featured singers.
- Manage categories.
- Review user reports.
- View system activity.

Implement role-based permissions and secure administrator access.

# 12. DATABASE DESIGN

Design a normalized PostgreSQL database.

Required tables:

- profiles
- user_roles
- singer_profiles
- audio_tracks
- audio_metadata
- audio_likes
- audio_comments
- comment_replies
- user_followers
- saved_tracks
- music_categories
- track_tags
- track_reports
- user_reports
- moderation_queue
- admin_actions
- platform_settings
- notifications
- producer_inquiries
- playback_events

Every table must include appropriate:
- Primary keys.
- Foreign keys.
- Created timestamps.
- Updated timestamps where applicable.
- Database indexes.
- Data validation constraints.

Use Row Level Security on all user-sensitive tables.

# 13. STORAGE AND AUDIO SECURITY

Use Cloudflare R2 for private audio storage.

Requirements:
- Private buckets.
- Signed temporary playback URLs.
- Secure upload authorization.
- File type validation.
- File size validation.
- Ownership verification.
- Restricted access to unpublished recordings.
- Secure deletion workflows.

Never expose Cloudflare credentials in the mobile application.

Use backend-controlled upload authorization.

# 14. VISUAL IDENTITY AND UI/UX

Brand name:
SAWT | صوت

Design direction:
Premium, modern, minimal, elegant.

Colors:
- Deep black.
- Charcoal.
- Metallic gold.
- White typography.

Logo:
A minimal golden sound waveform.

Do not use:
- Crowded interfaces.
- Unnecessary decorative elements.
- Bright random colors.
- Generic social media layouts.

Design screens:
1. Splash screen.
2. Onboarding.
3. Login.
4. Registration.
5. Home.
6. Discover.
7. Audio player.
8. Record audio.
9. Upload audio.
10. Singer profile.
11. Notifications.
12. Saved recordings.
13. User settings.
14. Producer discovery.
15. Admin web dashboard.

# 15. NOTIFICATIONS

Implement notifications for:
- New followers.
- Likes.
- Comments.
- Recording approval.
- Recording rejection.
- Administrative announcements.
- Collaboration inquiries.

Support in-app notifications first and prepare the architecture for push notifications.

# 16. COPYRIGHT AND CONTENT PROTECTION

Implement:
- User confirmation of ownership or authorization before publishing.
- Copyright complaint reporting.
- Audio removal requests.
- Moderation history.
- Clear content ownership policies.

Do not claim that uploading a recording automatically establishes legal ownership.

# 17. APPLICATION PERFORMANCE

Optimize:
- Audio loading.
- Image loading.
- Database queries.
- Pagination.
- Feed performance.
- Audio caching.
- Network error handling.

Never load all recordings at once.

Use pagination and lazy loading.

# 18. DEVELOPMENT METHODOLOGY

Develop in structured phases.

PHASE 1:
Project structure, design system, navigation, registration and authentication.

PHASE 2:
Database schema, Supabase integration, user profiles and RLS.

PHASE 3:
Audio recording, upload, private storage and playback.

PHASE 4:
Discovery feed, search, likes, comments and following.

PHASE 5:
Separate web administration dashboard.

PHASE 6:
Moderation, notifications and analytics.

PHASE 7:
Security testing, performance optimization and deployment preparation.

# 19. TESTING REQUIREMENTS

Test:
- Account registration.
- Login and logout.
- Profile creation.
- Audio recording.
- Audio upload.
- Audio playback.
- Five-work free limit.
- Administrator limit adjustment.
- Recording approval and rejection.
- Private audio security.
- Likes and comments.
- Following.
- Search.
- Unauthorized access prevention.
- Database RLS policies.
- Android responsiveness.

# 20. FINAL DELIVERY

Deliver:
- Complete Flutter project.
- Supabase database migrations.
- Database schema.
- RLS policies.
- Cloudflare R2 integration.
- Separate web admin dashboard.
- Environment configuration template.
- Setup instructions.
- Testing documentation.
- Deployment documentation.

Do not use mock data as a substitute for real backend functionality.

Do not mark incomplete features as completed.

Build SAWT as a real, scalable singing talent discovery platform.

PRODUCT IDENTITY:
SAWT | صوت
منبر ومنارة للمواهب الغنائية
A NEW VOICE DESERVES TO BE HEARD.
