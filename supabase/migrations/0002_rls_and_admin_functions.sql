-- SAWT | صوت - row level security, column grants and admin RPCs (phase 2).
-- Clients never write audio_tracks directly. Uploads and deletes go through
-- Edge Functions with the service role; admin decisions go through RPCs below.

-- Start from zero: no default access for anon, and authenticated gets only
-- what is granted explicitly below.
revoke all on all tables in schema public from anon;
revoke all on all tables in schema public from authenticated;

-- ---------------------------------------------------------------- helpers
-- Visibility of one track for the current viewer. Used by policies on related
-- tables so that they stay consistent with the audio_tracks policy.
create or replace function public.track_visible(p_track uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (
    select 1
    from public.audio_tracks t
    join public.profiles p on p.id = t.singer_id
    where t.id = p_track
      and t.status = 'approved'
      and t.visibility = 'public'
      and not p.is_suspended
      and not exists (
        select 1 from public.user_blocks b
        where b.blocker_id = auth.uid() and b.blocked_id = t.singer_id
      )
  );
$$;

-- ---------------------------------------------------------------- enable RLS
alter table public.platform_settings enable row level security;
alter table public.profiles enable row level security;
alter table public.user_roles enable row level security;
alter table public.music_categories enable row level security;
alter table public.singer_profiles enable row level security;
alter table public.audio_tracks enable row level security;
alter table public.audio_metadata enable row level security;
alter table public.track_tags enable row level security;
alter table public.audio_likes enable row level security;
alter table public.audio_comments enable row level security;
alter table public.comment_replies enable row level security;
alter table public.user_followers enable row level security;
alter table public.user_blocks enable row level security;
alter table public.saved_tracks enable row level security;
alter table public.playback_events enable row level security;
alter table public.track_reports enable row level security;
alter table public.user_reports enable row level security;
alter table public.moderation_queue enable row level security;
alter table public.admin_actions enable row level security;
alter table public.notifications enable row level security;
alter table public.producer_inquiries enable row level security;

-- ---------------------------------------------------------------- platform_settings
grant select on public.platform_settings to authenticated;
create policy settings_read on public.platform_settings for select to authenticated using (true);

-- ---------------------------------------------------------------- profiles
grant select on public.profiles to authenticated;
grant update (full_name, country, avatar_url, preferred_locale) on public.profiles to authenticated;
create policy profiles_read on public.profiles for select to authenticated
  using (not is_suspended or id = auth.uid() or public.is_admin());
create policy profiles_update_own on public.profiles for update to authenticated
  using (id = auth.uid()) with check (id = auth.uid());

-- ---------------------------------------------------------------- roles
grant select on public.user_roles to authenticated;
create policy roles_read on public.user_roles for select to authenticated
  using (user_id = auth.uid() or public.is_admin());

-- ---------------------------------------------------------------- categories
grant select on public.music_categories to authenticated;
create policy categories_read on public.music_categories for select to authenticated
  using (is_active or public.is_admin());

-- ---------------------------------------------------------------- singers
grant select on public.singer_profiles to authenticated;
grant insert (user_id, artist_name, bio, genres, vocal_style) on public.singer_profiles to authenticated;
grant update (artist_name, bio, genres, vocal_style) on public.singer_profiles to authenticated;
-- verified and track_limit_override are deliberately NOT granted: admin only, via RPC.

create policy singers_read on public.singer_profiles for select to authenticated
  using (
    public.is_admin()
    or user_id = auth.uid()
    or exists (select 1 from public.profiles p where p.id = singer_profiles.user_id and not p.is_suspended)
  );
create policy singers_insert_own on public.singer_profiles for insert to authenticated
  with check (
    user_id = auth.uid()
    and exists (select 1 from public.profiles p where p.id = auth.uid() and p.user_type = 'singer')
  );
create policy singers_update_own on public.singer_profiles for update to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

-- ---------------------------------------------------------------- tracks
-- r2_key and file_sha256 are never readable by clients. Playback URLs are
-- issued by the audio-playback-url function after a visibility check.
grant select (id, singer_id, category_id, title, description, language, status, visibility,
              mime_type, size_bytes, rejection_reason, plays_count, likes_count,
              comments_count, submitted_at, published_at, created_at, updated_at)
  on public.audio_tracks to authenticated;
grant update (title, description, category_id, language) on public.audio_tracks to authenticated;

create policy tracks_read on public.audio_tracks for select to authenticated
  using (public.is_admin() or singer_id = auth.uid() or public.track_visible(id));
create policy tracks_update_owner on public.audio_tracks for update to authenticated
  using (singer_id = auth.uid()) with check (singer_id = auth.uid());

grant select on public.audio_metadata to authenticated;
create policy metadata_read on public.audio_metadata for select to authenticated
  using (public.is_admin() or public.track_visible(track_id)
         or exists (select 1 from public.audio_tracks t where t.id = track_id and t.singer_id = auth.uid()));

grant select on public.track_tags to authenticated;
create policy tags_read on public.track_tags for select to authenticated
  using (public.is_admin() or public.track_visible(track_id)
         or exists (select 1 from public.audio_tracks t where t.id = track_id and t.singer_id = auth.uid()));

-- ---------------------------------------------------------------- likes, follows, saves, blocks
grant select, insert, delete on public.audio_likes to authenticated;
create policy likes_read on public.audio_likes for select to authenticated
  using (user_id = auth.uid() or public.is_admin() or public.track_visible(track_id));
create policy likes_insert on public.audio_likes for insert to authenticated
  with check (user_id = auth.uid() and public.track_visible(track_id));
create policy likes_delete on public.audio_likes for delete to authenticated
  using (user_id = auth.uid());

grant select, insert, delete on public.user_followers to authenticated;
create policy follows_read on public.user_followers for select to authenticated using (true);
create policy follows_insert on public.user_followers for insert to authenticated
  with check (follower_id = auth.uid());
create policy follows_delete on public.user_followers for delete to authenticated
  using (follower_id = auth.uid());

grant select, insert, delete on public.user_blocks to authenticated;
create policy blocks_own on public.user_blocks for all to authenticated
  using (blocker_id = auth.uid()) with check (blocker_id = auth.uid());

grant select, insert, delete on public.saved_tracks to authenticated;
create policy saved_own on public.saved_tracks for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid() and public.track_visible(track_id));

-- ---------------------------------------------------------------- comments and replies
grant select, insert, delete on public.audio_comments to authenticated;
grant update (body, is_hidden) on public.audio_comments to authenticated;
create policy comments_read on public.audio_comments for select to authenticated
  using (
    public.is_admin()
    or user_id = auth.uid()
    or (not is_hidden and public.track_visible(track_id))
  );
create policy comments_insert on public.audio_comments for insert to authenticated
  with check (user_id = auth.uid() and not is_hidden and public.track_visible(track_id));
create policy comments_update_own on public.audio_comments for update to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy comments_update_admin on public.audio_comments for update to authenticated
  using (public.is_admin()) with check (public.is_admin());
create policy comments_delete on public.audio_comments for delete to authenticated
  using (user_id = auth.uid() or public.is_admin());

grant select, insert, delete on public.comment_replies to authenticated;
grant update (body, is_hidden) on public.comment_replies to authenticated;
create policy replies_read on public.comment_replies for select to authenticated
  using (
    public.is_admin()
    or user_id = auth.uid()
    or exists (
      select 1 from public.audio_comments c
      where c.id = comment_id and not c.is_hidden and public.track_visible(c.track_id)
    )
  );
create policy replies_insert on public.comment_replies for insert to authenticated
  with check (
    user_id = auth.uid()
    and not is_hidden
    and exists (
      select 1 from public.audio_comments c
      where c.id = comment_id and not c.is_hidden and public.track_visible(c.track_id)
    )
  );
create policy replies_update_own on public.comment_replies for update to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy replies_update_admin on public.comment_replies for update to authenticated
  using (public.is_admin()) with check (public.is_admin());
create policy replies_delete on public.comment_replies for delete to authenticated
  using (user_id = auth.uid() or public.is_admin());

-- ---------------------------------------------------------------- playback
grant select, insert on public.playback_events to authenticated;
create policy playback_insert on public.playback_events for insert to authenticated
  with check (user_id = auth.uid() and public.track_visible(track_id));
create policy playback_admin_read on public.playback_events for select to authenticated
  using (public.is_admin());

-- ---------------------------------------------------------------- reports
grant select, insert on public.track_reports to authenticated;
grant update (status) on public.track_reports to authenticated;
create policy track_reports_insert on public.track_reports for insert to authenticated
  with check (reporter_id = auth.uid() and public.track_visible(track_id));
create policy track_reports_read on public.track_reports for select to authenticated
  using (reporter_id = auth.uid() or public.is_admin());
create policy track_reports_admin on public.track_reports for update to authenticated
  using (public.is_admin()) with check (public.is_admin());

grant select, insert on public.user_reports to authenticated;
grant update (status) on public.user_reports to authenticated;
create policy user_reports_insert on public.user_reports for insert to authenticated
  with check (reporter_id = auth.uid());
create policy user_reports_read on public.user_reports for select to authenticated
  using (reporter_id = auth.uid() or public.is_admin());
create policy user_reports_admin on public.user_reports for update to authenticated
  using (public.is_admin()) with check (public.is_admin());

-- ---------------------------------------------------------------- admin-only tables
grant select on public.moderation_queue to authenticated;
create policy queue_admin on public.moderation_queue for select to authenticated
  using (public.is_admin());

grant select on public.admin_actions to authenticated;
create policy admin_actions_read on public.admin_actions for select to authenticated
  using (public.is_admin());

-- ---------------------------------------------------------------- notifications
grant select, update (read_at) on public.notifications to authenticated;
create policy notifications_read on public.notifications for select to authenticated
  using (user_id = auth.uid());
create policy notifications_mark_read on public.notifications for update to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

-- ---------------------------------------------------------------- producer inquiries
grant select, insert on public.producer_inquiries to authenticated;
grant update (status) on public.producer_inquiries to authenticated;
create policy inquiries_insert on public.producer_inquiries for insert to authenticated
  with check (
    producer_id = auth.uid()
    and exists (select 1 from public.profiles p where p.id = auth.uid() and p.user_type = 'producer')
    and (track_id is null or public.track_visible(track_id))
  );
create policy inquiries_read on public.producer_inquiries for select to authenticated
  using (producer_id = auth.uid() or singer_id = auth.uid() or public.is_admin());
create policy inquiries_singer_status on public.producer_inquiries for update to authenticated
  using (singer_id = auth.uid()) with check (singer_id = auth.uid());

-- ---------------------------------------------------------------- admin RPCs
-- Every admin action checks is_admin() and writes an audit row in admin_actions.

create or replace function public.admin_review_track(p_track uuid, p_action text, p_reason text default null)
returns void language plpgsql security definer set search_path = public as $$
declare
  t public.audio_tracks;
  v_type text;
begin
  if not public.is_admin() then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;

  select * into t from public.audio_tracks where id = p_track for update;
  if not found then
    raise exception 'NOT_FOUND' using errcode = 'P0002';
  end if;

  if p_action in ('approve', 'reject') and t.status <> 'pending_review' then
    raise exception 'INVALID_STATE';
  end if;

  if p_action = 'approve' then
    update public.audio_tracks
    set status = 'approved', visibility = 'public', published_at = now(), rejection_reason = null
    where id = p_track;
    v_type := 'track_approved';
  elsif p_action = 'reject' then
    if coalesce(btrim(p_reason), '') = '' then
      raise exception 'REASON_REQUIRED';
    end if;
    update public.audio_tracks set status = 'rejected', rejection_reason = p_reason where id = p_track;
    v_type := 'track_rejected';
  elsif p_action = 'hide' then
    update public.audio_tracks set status = 'hidden' where id = p_track;
    v_type := 'track_hidden';
  else
    raise exception 'INVALID_ACTION';
  end if;

  update public.moderation_queue set closed_at = now() where track_id = p_track;

  insert into public.admin_actions (admin_id, action, target_type, target_id, details)
  values (auth.uid(), p_action, 'audio_track', p_track::text, jsonb_build_object('reason', p_reason));

  insert into public.notifications (user_id, type, payload)
  values (t.singer_id, v_type, jsonb_build_object('track_id', p_track, 'reason', p_reason));
end $$;

create or replace function public.admin_set_track_limit(p_singer uuid, p_limit int)
returns void language plpgsql security definer set search_path = public as $$
begin
  if not public.is_admin() then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  if p_limit is not null and p_limit < 0 then
    raise exception 'INVALID_LIMIT';
  end if;
  update public.singer_profiles set track_limit_override = p_limit where user_id = p_singer;
  insert into public.admin_actions (admin_id, action, target_type, target_id, details)
  values (auth.uid(), 'set_track_limit', 'singer', p_singer::text, jsonb_build_object('limit', p_limit));
end $$;

create or replace function public.admin_set_setting(p_key text, p_value jsonb)
returns void language plpgsql security definer set search_path = public as $$
begin
  if not public.is_admin() then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  insert into public.platform_settings (key, value, updated_by)
  values (p_key, p_value, auth.uid())
  on conflict (key) do update set value = excluded.value, updated_at = now(), updated_by = auth.uid();
  insert into public.admin_actions (admin_id, action, target_type, target_id, details)
  values (auth.uid(), 'set_setting', 'setting', p_key, jsonb_build_object('value', p_value));
end $$;

create or replace function public.admin_set_suspended(p_user uuid, p_suspended boolean, p_reason text default null)
returns void language plpgsql security definer set search_path = public as $$
begin
  if not public.is_admin() then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  update public.profiles
  set is_suspended = p_suspended, suspended_reason = case when p_suspended then p_reason else null end
  where id = p_user;
  insert into public.admin_actions (admin_id, action, target_type, target_id, details)
  values (auth.uid(), case when p_suspended then 'suspend' else 'unsuspend' end, 'user', p_user::text,
          jsonb_build_object('reason', p_reason));
end $$;

-- Only signed-in users may call the admin RPCs, and each one still checks is_admin().
revoke execute on function public.admin_review_track(uuid, text, text) from public, anon;
revoke execute on function public.admin_set_track_limit(uuid, int) from public, anon;
revoke execute on function public.admin_set_setting(text, jsonb) from public, anon;
revoke execute on function public.admin_set_suspended(uuid, boolean, text) from public, anon;
grant execute on function public.admin_review_track(uuid, text, text) to authenticated;
grant execute on function public.admin_set_track_limit(uuid, int) to authenticated;
grant execute on function public.admin_set_setting(text, jsonb) to authenticated;
grant execute on function public.admin_set_suspended(uuid, boolean, text) to authenticated;

-- Helpers used inside RLS and by the Edge Functions.
revoke execute on function public.can_publish(uuid) from public, anon;
revoke execute on function public.effective_track_limit(uuid) from public, anon;
grant execute on function public.can_publish(uuid) to authenticated, service_role;
grant execute on function public.is_admin() to authenticated;
grant execute on function public.track_visible(uuid) to authenticated;
