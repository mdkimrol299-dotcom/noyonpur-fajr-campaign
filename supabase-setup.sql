-- Noyonpur Fajr Campaign: compatible with the existing attendance table
-- Existing columns: id, member_name, member_code, attendance_date, fajr_time, present, created_at
-- Public read/insert is enabled for the campaign website.
alter table public.attendance enable row level security;

drop policy if exists "Public can read attendance" on public.attendance;
create policy "Public can read attendance"
on public.attendance for select to anon, authenticated
using (true);

drop policy if exists "Public can submit attendance" on public.attendance;
create policy "Public can submit attendance"
on public.attendance for insert to anon, authenticated
with check (true);

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'campaign-media',
  'campaign-media',
  true,
  52428800,
  array['image/jpeg','image/png','image/webp','image/gif','video/mp4','video/webm','video/quicktime']
)
on conflict (id) do update
set public = true,
    file_size_limit = 52428800,
    allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "Public can view campaign media" on storage.objects;
create policy "Public can view campaign media"
on storage.objects for select to anon, authenticated
using (bucket_id = 'campaign-media');

drop policy if exists "Public can upload campaign media" on storage.objects;
create policy "Public can upload campaign media"
on storage.objects for insert to anon, authenticated
with check (bucket_id = 'campaign-media');
