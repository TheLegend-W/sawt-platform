// POST { title, category_id?, language?, size_bytes, mime_type, file_sha256, ownership_confirmed }
// Creates an upload_pending track and returns a 15-minute presigned PUT URL.
import { createClient } from 'npm:@supabase/supabase-js@2';
import { json, requireEnv } from '../_shared/http.ts';
import { presignUrl } from '../_shared/r2.ts';

const MIME_EXT: Record<string, string> = {
  'audio/mpeg': 'mp3',
  'audio/wav': 'wav',
  'audio/x-wav': 'wav',
  'audio/mp4': 'm4a',
  'audio/x-m4a': 'm4a',
  'audio/aac': 'aac',
};

Deno.serve(async (req) => {
  if (req.method !== 'POST') return json({ error: 'METHOD_NOT_ALLOWED' }, 405);

  const userClient = createClient(requireEnv('SUPABASE_URL'), requireEnv('SUPABASE_ANON_KEY'), {
    global: { headers: { Authorization: req.headers.get('Authorization') ?? '' } },
  });
  const { data: { user }, error: authErr } = await userClient.auth.getUser();
  if (authErr || !user) return json({ error: 'UNAUTHORIZED' }, 401);

  const body = await req.json().catch(() => null);
  if (!body) return json({ error: 'INVALID_BODY' }, 400);

  const title = typeof body.title === 'string' ? body.title.trim() : '';
  const sizeBytes = Number(body.size_bytes);
  const mime = String(body.mime_type ?? '');
  const sha = String(body.file_sha256 ?? '').toLowerCase();
  const language = ['ar', 'en', 'other'].includes(body.language) ? body.language : 'ar';

  if (!title || title.length > 120) return json({ error: 'INVALID_TITLE' }, 400);
  if (!Number.isInteger(sizeBytes) || sizeBytes <= 0) return json({ error: 'INVALID_SIZE' }, 400);
  if (!/^[a-f0-9]{64}$/.test(sha)) return json({ error: 'INVALID_HASH' }, 400);
  if (body.ownership_confirmed !== true) return json({ error: 'OWNERSHIP_CONFIRMATION_REQUIRED' }, 400);

  const admin = createClient(requireEnv('SUPABASE_URL'), requireEnv('SUPABASE_SERVICE_ROLE_KEY'), {
    auth: { persistSession: false, autoRefreshToken: false },
  });

  const { data: settings } = await admin
    .from('platform_settings')
    .select('key, value')
    .in('key', ['max_upload_bytes', 'allowed_audio_mimes']);
  const cfg = Object.fromEntries((settings ?? []).map((s) => [s.key, s.value]));

  if (sizeBytes > Number(cfg.max_upload_bytes)) return json({ error: 'FILE_TOO_LARGE' }, 413);
  if (!(cfg.allowed_audio_mimes as string[]).includes(mime)) return json({ error: 'UNSUPPORTED_TYPE' }, 415);

  const { data: profile } = await admin
    .from('profiles').select('is_suspended, user_type').eq('id', user.id).maybeSingle();
  if (!profile || profile.is_suspended) return json({ error: 'ACCOUNT_NOT_ALLOWED' }, 403);

  const { data: singer } = await admin
    .from('singer_profiles').select('user_id').eq('user_id', user.id).maybeSingle();
  if (!singer) return json({ error: 'SINGER_PROFILE_REQUIRED' }, 403);

  const { data: allowed, error: limitErr } = await admin.rpc('can_publish', { p_singer: user.id });
  if (limitErr) return json({ error: 'DB_ERROR' }, 500);
  if (!allowed) return json({ error: 'TRACK_LIMIT_REACHED' }, 403);

  const trackId = crypto.randomUUID();
  const r2Key = `tracks/${user.id}/${trackId}.${MIME_EXT[mime]}`;

  const { error: insErr } = await admin.from('audio_tracks').insert({
    id: trackId,
    singer_id: user.id,
    category_id: body.category_id ?? null,
    title,
    description: typeof body.description === 'string' ? body.description.slice(0, 1000) : null,
    language,
    status: 'upload_pending',
    visibility: 'public',
    mime_type: mime,
    size_bytes: sizeBytes,
    file_sha256: sha,
    r2_key: r2Key,
  });
  if (insErr) {
    // 23505 = unique_violation: same file already live for this singer.
    if (insErr.code === '23505') return json({ error: 'DUPLICATE_UPLOAD' }, 409);
    return json({ error: 'DB_ERROR' }, 500);
  }

  const uploadUrl = await presignUrl('PUT', r2Key, 900);
  return json({
    track_id: trackId,
    upload_url: uploadUrl,
    expires_in: 900,
    required_headers: { 'Content-Type': mime },
  });
});
