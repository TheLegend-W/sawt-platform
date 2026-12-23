-- SAWT | صوت - admin analytics (phase 6). One RPC returns a summary for a window.
-- Admin-only: checks is_admin() itself, like every other admin RPC.

create or replace function public.admin_stats(p_days int default 7)
returns jsonb language plpgsql security definer set search_path = public as $$
declare
  since timestamptz := now() - make_interval(days => greatest(p_days, 1));
  result jsonb;
begin
  if not public.is_admin() then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;

  select jsonb_build_object(
    'new_users',   (select count(*) from public.profiles where created_at >= since),
    'submissions', (select count(*) from public.audio_tracks where submitted_at >= since),
    'approvals',   (select count(*) from public.admin_actions where action = 'approve' and created_at >= since),
    'rejections',  (select count(*) from public.admin_actions where action = 'reject' and created_at >= since),
    'plays',       (select count(*) from public.playback_events where event = 'start' and created_at >= since),
    'top_tracks',  (select coalesce(jsonb_agg(t), '[]'::jsonb) from (
                      select id, title, plays_count, likes_count
                      from public.audio_tracks
                      where status = 'approved'
                      order by plays_count desc
                      limit 10) t)
  ) into result;

  return result;
end $$;

revoke execute on function public.admin_stats(int) from public, anon;
grant execute on function public.admin_stats(int) to authenticated;
