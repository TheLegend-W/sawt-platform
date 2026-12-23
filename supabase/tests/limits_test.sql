-- SAWT | صوت - database checks for the track limit and duplicate protection.
-- Run against a LOCAL Supabase database inside a transaction, then roll back:
--   supabase db reset
--   psql "$LOCAL_DB_URL" -v ON_ERROR_STOP=1 -c "begin;" -f supabase/tests/limits_test.sql -c "rollback;"
-- If inserting into auth.users fails because of required columns in your Supabase
-- version, add those columns here. The test itself does not change.
-- Any failed check raises an exception, which stops the run with ON_ERROR_STOP=1.

do $$
declare
  s uuid := gen_random_uuid();
  i int;
  caught text;
begin
  insert into auth.users (id, email, raw_user_meta_data)
  values (s, 'limit-test@example.com',
          '{"username":"limit_test","full_name":"Limit Test","user_type":"singer"}'::jsonb);
  insert into public.singer_profiles (user_id, artist_name) values (s, 'Limit Test');

  -- 1. The default limit is 5: five submissions pass.
  for i in 1..5 loop
    insert into public.audio_tracks (singer_id, title, mime_type, size_bytes, r2_key, file_sha256, status)
    values (s, 'track ' || i, 'audio/mpeg', 100, 'test/' || s || '/' || i,
            lpad(to_hex(i), 64, '0'), 'pending_review');
  end loop;

  -- 2. The sixth submission is rejected by the trigger.
  caught := null;
  begin
    insert into public.audio_tracks (singer_id, title, mime_type, size_bytes, r2_key, file_sha256, status)
    values (s, 'track 6', 'audio/mpeg', 100, 'test/' || s || '/6', lpad(to_hex(6), 64, '0'), 'pending_review');
  exception when others then
    caught := sqlerrm;
  end;
  if caught is null or caught not like '%TRACK_LIMIT_REACHED%' then
    raise exception 'FAIL 2: sixth submission should be refused, got: %', coalesce(caught, 'no error');
  end if;

  -- 3. Rejecting one work frees a slot.
  update public.audio_tracks set status = 'rejected', rejection_reason = 'test'
  where singer_id = s and title = 'track 1';
  insert into public.audio_tracks (singer_id, title, mime_type, size_bytes, r2_key, file_sha256, status)
  values (s, 'track 6b', 'audio/mpeg', 100, 'test/' || s || '/6b', lpad(to_hex(60), 64, '0'), 'pending_review');

  -- 4. A per-singer override raises the limit.
  update public.singer_profiles set track_limit_override = 7 where user_id = s;
  insert into public.audio_tracks (singer_id, title, mime_type, size_bytes, r2_key, file_sha256, status)
  values (s, 'track 7', 'audio/mpeg', 100, 'test/' || s || '/7', lpad(to_hex(70), 64, '0'), 'pending_review');
  if not public.can_publish(s) then
    -- 6 counted items with limit 7 means one more is allowed.
    raise exception 'FAIL 4: override of 7 should still allow publishing';
  end if;

  -- 5. The same file hash cannot be live twice for one singer.
  caught := null;
  begin
    insert into public.audio_tracks (singer_id, title, mime_type, size_bytes, r2_key, file_sha256, status)
    values (s, 'duplicate', 'audio/mpeg', 100, 'test/' || s || '/dup', lpad(to_hex(70), 64, '0'), 'upload_pending');
  exception when unique_violation then
    caught := 'unique_violation';
  end;
  if caught is distinct from 'unique_violation' then
    raise exception 'FAIL 5: duplicate hash should be refused';
  end if;

  -- 6. Counters: a like on an approved track increments likes_count.
  -- (Covered by triggers; exercised in a later integration run with two real users.)

  raise notice 'limits_test: all checks passed';
end $$;
