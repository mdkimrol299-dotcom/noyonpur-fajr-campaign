-- নয়নপুর ফজর ক্যাম্পেইন: ডাটাবেজ ও Storage সেটআপ
-- Supabase Dashboard > SQL Editor-এ সম্পূর্ণ স্ক্রিপ্টটি চালাতে হবে।

-- ১) পাঁচ ওয়াক্ত নামাজের কলাম নিশ্চিত করা
alter table public.attendance
add column if not exists prayer_name text not null default 'ফজর';

-- ২) API role-গুলোর টেবিল ব্যবহারের অনুমতি
grant usage on schema public to anon, authenticated;
grant select, insert on table public.attendance to anon, authenticated;
grant usage, select on all sequences in schema public to anon, authenticated;

-- ৩) Row Level Security এবং নীতিমালা
alter table public.attendance enable row level security;

drop policy if exists "Public can read attendance" on public.attendance;
create policy "Public can read attendance"
on public.attendance for select to anon, authenticated
using (true);

drop policy if exists "Public can submit attendance" on public.attendance;
create policy "Public can submit attendance"
on public.attendance for insert to anon, authenticated
with check (
  prayer_name in ('ফজর','যোহর','আসর','মাগরিব','এশা')
);

-- ৪) ছবি/ভিডিও গ্যালারির Storage bucket
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'campaign-media','campaign-media',true,52428800,
  array['image/jpeg','image/png','image/webp','image/gif','video/mp4','video/webm','video/quicktime']
)
on conflict (id) do update set
  public=true,
  file_size_limit=52428800,
  allowed_mime_types=excluded.allowed_mime_types;

drop policy if exists "Public can view campaign media" on storage.objects;
create policy "Public can view campaign media"
on storage.objects for select to anon, authenticated
using (bucket_id='campaign-media');

drop policy if exists "Public can upload campaign media" on storage.objects;
create policy "Public can upload campaign media"
on storage.objects for insert to anon, authenticated
with check (bucket_id='campaign-media');
