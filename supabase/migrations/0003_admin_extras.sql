-- SAWT | صوت - admin extras (phase 5 prerequisites).
-- Adds verified-badge control and category management, both admin-only.

create or replace function public.admin_set_verified(p_singer uuid, p_verified boolean)
returns void language plpgsql security definer set search_path = public as $$
begin
  if not public.is_admin() then
    raise exception 'FORBIDDEN' using errcode = '42501';
  end if;
  update public.singer_profiles set verified = p_verified where user_id = p_singer;
  insert into public.admin_actions (admin_id, action, target_type, target_id, details)
  values (auth.uid(), case when p_verified then 'verify' else 'unverify' end, 'singer', p_singer::text, '{}'::jsonb);
end $$;

revoke execute on function public.admin_set_verified(uuid, boolean) from public, anon;
grant execute on function public.admin_set_verified(uuid, boolean) to authenticated;

-- Category management: admins only. Clients keep read access from 0002.
grant insert, update, delete on public.music_categories to authenticated;
create policy categories_admin_write on public.music_categories
  for all to authenticated
  using (public.is_admin())
  with check (public.is_admin());
