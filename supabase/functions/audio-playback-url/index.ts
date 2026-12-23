// POST { track_id } -> short-lived GET URL for playback.
// Visibility is decided by RLS through the caller's own token, so this function
// cannot be used to read tracks the caller is not allowed to see.
import { createClient } from 'npm:@supabase/supabase-js@2';
import { json, requireEnv } from '../_shared/http.ts';
import { presignUrl } from '../_shared/r2.ts';

Deno.serve(async (req) => {
  if (req.method !== 'POST') return json({ error: 'METHOD_NOT_ALLOWED' }, 405);

  const authHeader = req.headers.get('Authorization') ?? '';
  const userClient = createClient(requireEnv('SUPABASE_URL'), requireEnv('SUPABASE_ANON_KEY'), {
    global: { headers: { Authorization: authHeader } },
  });
  const { data: { user }, error: authErr } = await userClient.auth.getUser();
  if (authErr || !user) return json({ error: 'UNAUTHORIZED' }, 401);

  const body = await req.json().catch(() => null);
  const trackId = typeof body?.track_id === 'string' ? body.track_id : '';
  if (!trackId) return json({ error: 'INVALID_BODY' }, 400);

  // RLS check: returns a row only if this caller may see the track.
  const { data: visible } = await userClient
    .from('audio_tracks').select('id').eq('id', trackId).maybeSingle();
  if (!visible) return json({ error: 'NOT_FOUND' }, 404);

  const admin = createClient(requireEnv('SUPABASE_URL'), requireEnv('SUPABASE_SERVICE_ROLE_KEY'), {
    auth: { persistSession: false, autoRefreshToken: false },
  });
  const { data: track } = await admin
    .from('audio_tracks').select('r2_key').eq('id', trackId).single();
  if (!track) return json({ error: 'NOT_FOUND' }, 404);

  const url = await presignUrl('GET', track.r2_key, 600);

  // Best-effort analytics; a failed insert must not block playback.
  await userClient.from('playback_events').insert({ track_id: trackId, user_id: user.id, event: 'start' });

  return json({ url, expires_in: 600 });
});
