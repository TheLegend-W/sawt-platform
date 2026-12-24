-- Grants the admin role to one user, by email.
-- 1. Replace the email below.
-- 2. Run it in Supabase: SQL Editor, then Run.
-- The user must already have signed up in the app (or be created in Auth).
-- Admin access is still enforced by RLS and by the admin RPCs.

insert into public.user_roles (user_id, role)
select id, 'admin'
from auth.users
where email = 'YOUR_EMAIL_HERE'
on conflict do nothing;

-- Check it worked: should return one row with role = admin.
select u.email, r.role
from public.user_roles r
join auth.users u on u.id = r.user_id
where r.role = 'admin';
