-- SAWT | صوت - core schema (phase 2, spec section 12).
-- Every trigger function is SECURITY DEFINER because it must read or write rows
-- that the calling user cannot see or change under RLS (counters, queue, limits).

create type user_type as enum ('singer', 'listener', 'producer');
create type app_role as enum ('admin', 'moderator');
create type track_status as enum ('upload_pending', 'pending_review', 'approved', 'rejected', 'hidden', 'deleted');
create type track_visibility as enum ('public', 'private');
create type report_status as enum ('open', 'reviewing', 'resolved', 'dismissed');
create type inquiry_status as enum ('new', 'read', 'replied', 'closed');

-- ---------------------------------------------------------------- helpers
create or replace function public.touch_updated_at() returns trigger
language plpgsql as $$
begin
  new.updated_at := now();
  return new;
end $$;

create or replace function public.is_admin() returns boolean
language plpgsql stable security definer set search_path = public as $$
begin
  return exists (
    select 1 from public.user_roles r
    where r.user_id = auth.uid() and r.role = 'admin'
  );
end $$;

-- ---------------------------------------------------------------- settings
create table public.platform_settings (
  key text primary key,
  value jsonb not null,
  updated_at timestamptz not null default now(),
  updated_by uuid references auth.users(id) on delete set null
);

insert into public.platform_settings (key, value) values
  ('free_track_limit', '5'),
  ('max_upload_bytes', '52428800'),
  ('allowed_audio_mimes', '["audio/mpeg","audio/wav","audio/x-wav","audio/mp4","audio/x-m4a","audio/aac"]')
on conflict (key) do nothing;

-- ---------------------------------------------------------------- identity
create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  username text not null unique check (username ~ '^[a-z0-9_]{3,30}$'),
  full_name text not null check (char_length(full_name) between 2 and 80),
  country text check (char_length(country) between 2 and 60),
  avatar_url text check (char_length(avatar_url) <= 500),
  user_type user_type not null default 'listener',
  preferred_locale text not null default 'ar' check (preferred_locale in ('ar', 'en')),
  is_suspended boolean not null default false,
  suspended_reason text check (char_length(suspended_reason) <= 500),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.user_roles (
  user_id uuid not null references auth.users(id) on delete cascade,
  role app_role not null,
  granted_at timestamptz not null default now(),
  granted_by uuid references auth.users(id) on delete set null,
  primary key (user_id, role)
);

create or replace function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = public as $$
declare
  v_type text := coalesce(new.raw_user_meta_data ->> 'user_type', 'listener');
begin
  if v_type not in ('singer', 'listener', 'producer') then
    v_type := 'listener';
  end if;
  insert into public.profiles (id, username, full_name, country, user_type)
  values (
    new.id,
    lower(coalesce(new.raw_user_meta_data ->> 'username',
                   'user_' || substr(replace(new.id::text, '-', ''), 1, 10))),
    coalesce(new.raw_user_meta_data ->> 'full_name', 'User'),
    new.raw_user_meta_data ->> 'country',
    v_type::user_type
  );
  return new;
end $$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- ---------------------------------------------------------------- singers
create table public.music_categories (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique check (slug ~ '^[a-z0-9-]{2,40}$'),
  name_ar text not null check (char_length(name_ar) between 1 and 60),
  name_en text not null check (char_length(name_en) between 1 and 60),
  is_active boolean not null default true,
  sort_order int not null default 0,
  created_at timestamptz not null default now()
);

insert into public.music_categories (slug, name_ar, name_en, sort_order) values
  ('arabic-pop', 'بوب عربي', 'Arabic Pop', 1),
  ('egyptian', 'مصري', 'Egyptian', 2),
  ('khaleeji', 'خليجي', 'Khaleeji', 3),
  ('folk', 'شعبي', 'Folk', 4),
  ('classical-arabic', 'طرب أصيل', 'Classical Arabic', 5),
  ('rnb', 'آر آند بي', 'R&B', 6),
  ('jazz', 'جاز', 'Jazz', 7),
  ('acoustic', 'أكوستيك', 'Acoustic', 8),
  ('other', 'أخرى', 'Other', 9)
on conflict (slug) do nothing;

create table public.singer_profiles (
  user_id uuid primary key references public.profiles(id) on delete cascade,
  artist_name text not null check (char_length(artist_name) between 2 and 60),
  bio text check (char_length(bio) <= 500),
  genres text[] not null default '{}' check (cardinality(genres) <= 10),
  vocal_style text check (char_length(vocal_style) <= 40),
  verified boolean not null default false,
  track_limit_override int check (track_limit_override >= 0),
  followers_count int not null default 0 check (followers_count >= 0),
  published_count int not null default 0 check (published_count >= 0),
  total_plays bigint not null default 0 check (total_plays >= 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.audio_tracks (
  id uuid primary key default gen_random_uuid(),
  singer_id uuid not null references public.singer_profiles(user_id) on delete cascade,
  category_id uuid references public.music_categories(id) on delete set null,
  title text not null check (char_length(title) between 1 and 120),
  description text check (char_length(description) <= 1000),
  language text not null default 'ar' check (language in ('ar', 'en', 'other')),
  status track_status not null default 'upload_pending',
  visibility track_visibility not null default 'public',
  r2_key text not null unique,
  mime_type text not null,
  size_bytes bigint not null check (size_bytes > 0),
  file_sha256 text check (file_sha256 ~ '^[a-f0-9]{64}$'),
  rejection_reason text check (char_length(rejection_reason) <= 500),
  plays_count bigint not null default 0 check (plays_count >= 0),
  likes_count int not null default 0 check (likes_count >= 0),
  comments_count int not null default 0 check (comments_count >= 0),
  submitted_at timestamptz,
  published_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (status <> 'rejected' or rejection_reason is not null)
);

-- Duplicate-upload protection: the same file cannot be live twice for one singer.
create unique index uq_tracks_singer_sha
  on public.audio_tracks (singer_id, file_sha256)
  where file_sha256 is not null and status not in ('rejected', 'deleted');

create index idx_tracks_singer_status on public.audio_tracks (singer_id, status);
create index idx_tracks_feed on public.audio_tracks (status, visibility, published_at desc);
create index idx_tracks_category on public.audio_tracks (category_id);

create table public.audio_metadata (
  track_id uuid primary key references public.audio_tracks(id) on delete cascade,
  duration_ms int check (duration_ms > 0),
  codec text check (char_length(codec) <= 40),
  sample_rate_hz int check (sample_rate_hz > 0),
  channels smallint check (channels between 1 and 8),
  bitrate_kbps int check (bitrate_kbps > 0),
  created_at timestamptz not null default now()
);

create table public.track_tags (
  track_id uuid not null references public.audio_tracks(id) on delete cascade,
  tag text not null check (char_length(tag) between 1 and 30),
  created_at timestamptz not null default now(),
  primary key (track_id, tag)
);
create index idx_track_tags_tag on public.track_tags (tag);

-- ---------------------------------------------------------------- engagement
create table public.audio_likes (
  track_id uuid not null references public.audio_tracks(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (track_id, user_id)
);

create table public.audio_comments (
  id uuid primary key default gen_random_uuid(),
  track_id uuid not null references public.audio_tracks(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  body text not null check (char_length(body) between 1 and 1000),
  is_hidden boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index idx_comments_track on public.audio_comments (track_id, created_at);

create table public.comment_replies (
  id uuid primary key default gen_random_uuid(),
  comment_id uuid not null references public.audio_comments(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  body text not null check (char_length(body) between 1 and 1000),
  is_hidden boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index idx_replies_comment on public.comment_replies (comment_id, created_at);

create table public.user_followers (
  follower_id uuid not null references public.profiles(id) on delete cascade,
  followee_id uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (follower_id, followee_id),
  check (follower_id <> followee_id)
);
create index idx_followers_followee on public.user_followers (followee_id);

create table public.user_blocks (
  blocker_id uuid not null references public.profiles(id) on delete cascade,
  blocked_id uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (blocker_id, blocked_id),
  check (blocker_id <> blocked_id)
);

create table public.saved_tracks (
  user_id uuid not null references public.profiles(id) on delete cascade,
  track_id uuid not null references public.audio_tracks(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, track_id)
);

create table public.playback_events (
  id bigint generated always as identity primary key,
  track_id uuid not null references public.audio_tracks(id) on delete cascade,
  user_id uuid references public.profiles(id) on delete set null,
  event text not null check (event in ('start', 'complete')),
  created_at timestamptz not null default now()
);
create index idx_playback_track on public.playback_events (track_id, created_at);

-- ---------------------------------------------------------------- moderation
create table public.track_reports (
  id uuid primary key default gen_random_uuid(),
  track_id uuid not null references public.audio_tracks(id) on delete cascade,
  reporter_id uuid not null references public.profiles(id) on delete cascade,
  reason text not null check (reason in ('inappropriate', 'spam', 'copyright', 'other')),
  details text check (char_length(details) <= 1000),
  status report_status not null default 'open',
  created_at timestamptz not null default now(),
  unique (track_id, reporter_id)
);

create table public.user_reports (
  id uuid primary key default gen_random_uuid(),
  reported_user_id uuid not null references public.profiles(id) on delete cascade,
  reporter_id uuid not null references public.profiles(id) on delete cascade,
  reason text not null check (reason in ('harassment', 'spam', 'impersonation', 'other')),
  details text check (char_length(details) <= 1000),
  status report_status not null default 'open',
  created_at timestamptz not null default now(),
  check (reported_user_id <> reporter_id)
);

create table public.moderation_queue (
  id uuid primary key default gen_random_uuid(),
  track_id uuid not null unique references public.audio_tracks(id) on delete cascade,
  priority int not null default 0,
  assigned_to uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  closed_at timestamptz
);

create table public.admin_actions (
  id bigint generated always as identity primary key,
  admin_id uuid references auth.users(id) on delete set null,
  action text not null check (char_length(action) <= 60),
  target_type text not null check (char_length(target_type) <= 40),
  target_id text not null,
  details jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);
create index idx_admin_actions_created on public.admin_actions (created_at desc);

create table public.notifications (
  id bigint generated always as identity primary key,
  user_id uuid not null references public.profiles(id) on delete cascade,
  type text not null check (char_length(type) <= 40),
  payload jsonb not null default '{}'::jsonb,
  read_at timestamptz,
  created_at timestamptz not null default now()
);
create index idx_notifications_user on public.notifications (user_id, created_at desc);

create table public.producer_inquiries (
  id uuid primary key default gen_random_uuid(),
  producer_id uuid not null references public.profiles(id) on delete cascade,
  singer_id uuid not null references public.singer_profiles(user_id) on delete cascade,
  track_id uuid references public.audio_tracks(id) on delete set null,
  message text not null check (char_length(message) between 1 and 2000),
  status inquiry_status not null default 'new',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- ---------------------------------------------------------------- limits
-- Effective free limit: per-singer override if set, otherwise the global setting.
create or replace function public.effective_track_limit(p_singer uuid) returns int
language sql stable security definer set search_path = public as $$
  select coalesce(
    (select s.track_limit_override from public.singer_profiles s where s.user_id = p_singer),
    (select (ps.value #>> '{}')::int from public.platform_settings ps where ps.key = 'free_track_limit'),
    5
  );
$$;

-- A track counts against the limit once it is submitted for review, and keeps
-- counting while it is approved or hidden. Rejected and deleted tracks free a slot.
create or replace function public.can_publish(p_singer uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select (
    select count(*) from public.audio_tracks t
    where t.singer_id = p_singer and t.status in ('pending_review', 'approved', 'hidden')
  ) < public.effective_track_limit(p_singer);
$$;

create or replace function public.enforce_track_limit() returns trigger
language plpgsql security definer set search_path = public as $$
declare
  v_count int;
begin
  if new.status = 'pending_review' and (tg_op = 'INSERT' or (tg_op = 'UPDATE' and old.status is distinct from new.status)) then
    -- Serialise concurrent submissions from the same singer.
    perform pg_advisory_xact_lock(hashtextextended(new.singer_id::text, 0));
    select count(*) into v_count
    from public.audio_tracks t
    where t.singer_id = new.singer_id
      and t.status in ('pending_review', 'approved', 'hidden')
      and t.id <> new.id;
    if v_count >= public.effective_track_limit(new.singer_id) then
      raise exception 'TRACK_LIMIT_REACHED' using errcode = 'P0001';
    end if;
  end if;
  return new;
end $$;

create trigger trg_tracks_limit
  before insert or update of status on public.audio_tracks
  for each row execute function public.enforce_track_limit();

create or replace function public.enqueue_for_review() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if new.status = 'pending_review' then
    insert into public.moderation_queue (track_id) values (new.id)
    on conflict (track_id) do update set closed_at = null, created_at = now();
  end if;
  return new;
end $$;

create trigger trg_tracks_queue
  after insert or update of status on public.audio_tracks
  for each row execute function public.enqueue_for_review();

create or replace function public.recount_published() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  update public.singer_profiles s
  set published_count = (
    select count(*) from public.audio_tracks t
    where t.singer_id = new.singer_id and t.status = 'approved' and t.visibility = 'public'
  )
  where s.user_id = new.singer_id;
  return new;
end $$;

create trigger trg_tracks_published_count
  after update of status on public.audio_tracks
  for each row when (old.status is distinct from new.status)
  execute function public.recount_published();

-- ---------------------------------------------------------------- counters and notifications
create or replace function public.trg_likes() returns trigger
language plpgsql security definer set search_path = public as $$
declare v_owner uuid;
begin
  if tg_op = 'INSERT' then
    update public.audio_tracks set likes_count = likes_count + 1
    where id = new.track_id returning singer_id into v_owner;
    if v_owner is not null and v_owner <> new.user_id then
      insert into public.notifications (user_id, type, payload)
      values (v_owner, 'like', jsonb_build_object('track_id', new.track_id, 'actor_id', new.user_id));
    end if;
    return new;
  end if;
  update public.audio_tracks set likes_count = greatest(likes_count - 1, 0) where id = old.track_id;
  return old;
end $$;

create trigger trg_likes
  after insert or delete on public.audio_likes
  for each row execute function public.trg_likes();

create or replace function public.trg_comments() returns trigger
language plpgsql security definer set search_path = public as $$
declare v_owner uuid;
begin
  if tg_op = 'INSERT' then
    update public.audio_tracks set comments_count = comments_count + 1
    where id = new.track_id returning singer_id into v_owner;
    if v_owner is not null and v_owner <> new.user_id then
      insert into public.notifications (user_id, type, payload)
      values (v_owner, 'comment', jsonb_build_object('track_id', new.track_id, 'comment_id', new.id, 'actor_id', new.user_id));
    end if;
    return new;
  end if;
  update public.audio_tracks set comments_count = greatest(comments_count - 1, 0) where id = old.track_id;
  return old;
end $$;

create trigger trg_comments
  after insert or delete on public.audio_comments
  for each row execute function public.trg_comments();

create or replace function public.trg_follows() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if tg_op = 'INSERT' then
    update public.singer_profiles set followers_count = followers_count + 1
    where user_id = new.followee_id;
    insert into public.notifications (user_id, type, payload)
    values (new.followee_id, 'follow', jsonb_build_object('actor_id', new.follower_id));
    return new;
  end if;
  update public.singer_profiles set followers_count = greatest(followers_count - 1, 0)
  where user_id = old.followee_id;
  return old;
end $$;

create trigger trg_follows
  after insert or delete on public.user_followers
  for each row execute function public.trg_follows();

create or replace function public.trg_plays() returns trigger
language plpgsql security definer set search_path = public as $$
declare v_owner uuid;
begin
  if new.event = 'start' then
    update public.audio_tracks set plays_count = plays_count + 1
    where id = new.track_id returning singer_id into v_owner;
    update public.singer_profiles set total_plays = total_plays + 1
    where user_id = v_owner;
  end if;
  return new;
end $$;

create trigger trg_plays
  after insert on public.playback_events
  for each row execute function public.trg_plays();

-- Only admins may change the hidden flag on comments and replies.
create or replace function public.guard_hidden_flag() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if new.is_hidden is distinct from old.is_hidden and not public.is_admin() then
    raise exception 'FORBIDDEN_FIELD' using errcode = '42501';
  end if;
  return new;
end $$;

create trigger trg_comments_guard
  before update on public.audio_comments
  for each row execute function public.guard_hidden_flag();

create trigger trg_replies_guard
  before update on public.comment_replies
  for each row execute function public.guard_hidden_flag();

-- ---------------------------------------------------------------- updated_at
create trigger trg_profiles_touch before update on public.profiles
  for each row execute function public.touch_updated_at();
create trigger trg_singers_touch before update on public.singer_profiles
  for each row execute function public.touch_updated_at();
create trigger trg_tracks_touch before update on public.audio_tracks
  for each row execute function public.touch_updated_at();
create trigger trg_comments_touch before update on public.audio_comments
  for each row execute function public.touch_updated_at();
create trigger trg_replies_touch before update on public.comment_replies
  for each row execute function public.touch_updated_at();
create trigger trg_inquiries_touch before update on public.producer_inquiries
  for each row execute function public.touch_updated_at();
