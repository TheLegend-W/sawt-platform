// POST { track_id } after the client finished PUT-ing the file.
// Verifies the object exists in R2 with the declared size, then submits for review.
import { createClient } from 'npm:@supabase/supabase-js@2';
import { json, requireEnv } from '../_shared/http.ts';
import { presignUrl } from '../_shared/r2.ts';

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
    .from('audio_tracks')
    .select('id, singer_id, status, r2_key, size_bytes')
    .eq('id', trackId)
    .eq('singer_id', user.id)
    .maybeSingle();
  if (!track) return json({ error: 'NOT_FOUND' }, 404);
  if (track.status !== 'upload_pending') return json({ error: 'INVALID_STATE' }, 409);

  const headUrl = await presignUrl('HEAD', track.r2_key, 300);
  const head = await fetch(headUrl, { method: 'HEAD' });
  if (!head.ok) return json({ error: 'UPLOAD_NOT_FOUND' }, 409);
  if (Number(head.headers.get('content-length')) !== Number(track.size_bytes)) {
    return json({ error: 'SIZE_MISMATCH' }, 409);
  }

  const { error } = await admin
    .from('audio_tracks')
    .update({ status: 'pending_review', submitted_at: new Date().toISOString() })
    .eq('id', track.id);

  if (error) {
    if (error.message.includes('TRACK_LIMIT_REACHED')) return json({ error: 'TRACK_LIMIT_REACHED' }, 403);
    return json({ error: 'DB_ERROR' }, 500);
  }
  return json({ track_id: track.id, status: 'pending_review' });
});
