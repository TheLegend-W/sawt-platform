// POST { track_id } -> deletes an unpublished track (upload_pending, pending_review, rejected)
// from R2 first, then marks the row deleted. Approved tracks are removed by an admin.
import { createClient } from 'npm:@supabase/supabase-js@2';
import { json, requireEnv } from '../_shared/http.ts';
import { presignUrl } from '../_shared/r2.ts';

const DELETABLE = ['upload_pending', 'pending_review', 'rejected'];

Deno.serve(async (req) => {
  if (req.method !== 'POST') return json({ error: 'METHOD_NOT_ALLOWED' }, 405);

  const userClient = createClient(requireEnv('SUPABASE_URL'), requireEnv('SUPABASE_ANON_KEY'), {
    global: { headers: { Authorization: req.headers.get('Authorization') ?? '' } },
  });
  const { data: { user }, error: authErr } = await userClient.auth.getUser();
  if (authErr || !user) return json({ error: 'UNAUTHORIZED' }, 401);

  const body = await req.json().catch(() => null);
  const trackId = typeof body?.track_id === 'string' ? body.track_id : '';
  if (!trackId) return json({ error: 'INVALID_BODY' }, 400);

  const admin = createClient(requireEnv('SUPABASE_URL'), requireEnv('SUPABASE_SERVICE_ROLE_KEY'), {
    auth: { persistSession: false, autoRefreshToken: false },
  });
  const { data: track } = await admin
    .from('audio_tracks').select('id, singer_id, status, r2_key')
    .eq('id', trackId).eq('singer_id', user.id).maybeSingle();
  if (!track) return json({ error: 'NOT_FOUND' }, 404);
  if (!DELETABLE.includes(track.status)) return json({ error: 'INVALID_STATE' }, 409);

  // Remove the object first. If that fails, keep the row so the user can retry.
  const delUrl = await presignUrl('DELETE', track.r2_key, 300);
  const del = await fetch(delUrl, { method: 'DELETE' });
  if (!del.ok && del.status !== 404) return json({ error: 'STORAGE_ERROR' }, 502);

  const { error } = await admin.from('audio_tracks').update({ status: 'deleted' }).eq('id', track.id);
  if (error) return json({ error: 'DB_ERROR' }, 500);
  return json({ track_id: track.id, status: 'deleted' });
});
