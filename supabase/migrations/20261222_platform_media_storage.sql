-- GBSBFORYOU platform logo and public promotional media.
-- Only authenticated platform super admins can list, upload, replace, or delete files.
-- Public bucket permits direct public URL reads; listing remains protected by RLS.
insert into storage.buckets (id,name,public,file_size_limit,allowed_mime_types)
values ('platform-media','platform-media',true,26214400,
 array['image/png','image/jpeg','image/webp','image/svg+xml','image/gif','video/mp4','video/webm'])
on conflict (id) do update set public=true,file_size_limit=26214400,
 allowed_mime_types=excluded.allowed_mime_types;

drop policy if exists "platform media admin select" on storage.objects;
drop policy if exists "platform media admin insert" on storage.objects;
drop policy if exists "platform media admin update" on storage.objects;
drop policy if exists "platform media admin delete" on storage.objects;

create policy "platform media admin select" on storage.objects
for select to authenticated
using (bucket_id='platform-media' and public.is_platform_admin());

create policy "platform media admin insert" on storage.objects
for insert to authenticated
with check (bucket_id='platform-media' and public.is_platform_admin());

create policy "platform media admin update" on storage.objects
for update to authenticated
using (bucket_id='platform-media' and public.is_platform_admin())
with check (bucket_id='platform-media' and public.is_platform_admin());

create policy "platform media admin delete" on storage.objects
for delete to authenticated
using (bucket_id='platform-media' and public.is_platform_admin());
