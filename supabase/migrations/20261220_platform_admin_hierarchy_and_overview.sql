-- Platform-level Super Admin identity and read-only cross-shop overview.
-- Shop operational records remain protected by existing per-shop RLS policies.
create table if not exists public.platform_admins (
  user_id uuid primary key references auth.users(id) on delete cascade,
  email text not null,
  role text not null default 'super_admin' check (role in ('super_admin')),
  created_at timestamptz not null default now()
);
alter table public.platform_admins enable row level security;
revoke all on public.platform_admins from anon, authenticated;
grant select on public.platform_admins to authenticated;
drop policy if exists platform_admins_read_self on public.platform_admins;
create policy platform_admins_read_self on public.platform_admins
 for select to authenticated using (user_id = auth.uid());

insert into public.platform_admins(user_id,email,role)
select id, lower(email), 'super_admin'
from auth.users
where lower(email) = 'banjarajanmat@gmail.com'
on conflict (user_id) do update set email=excluded.email, role='super_admin';

create or replace function public.is_platform_admin()
returns boolean language sql stable security definer set search_path = ''
as $$
 select exists (select 1 from public.platform_admins pa where pa.user_id = (select auth.uid()));
$$;
revoke all on function public.is_platform_admin() from public, anon;
grant execute on function public.is_platform_admin() to authenticated;

create or replace function public.get_platform_admin_overview()
returns jsonb language plpgsql stable security definer set search_path = ''
as $$
declare result jsonb;
begin
 if (select auth.uid()) is null or not public.is_platform_admin() then
   raise exception 'platform admin access required' using errcode = '42501';
 end if;
 select jsonb_build_object(
  'shop_count',(select count(*) from public.shops),
  'member_count',(select count(*) from public.members),
  'active_subscriptions',(select count(*) from public.shop_subscriptions where status in ('active','trial') and (starts_at is null or starts_at<=now()) and (ends_at is null or ends_at>now())),
  'pending_verifications',(select count(*) from public.business_verifications where verification_status='pending'),
  'shops',coalesce((select jsonb_agg(jsonb_build_object(
    'id',s.id,'name',s.name,'business_type',s.business_type,'operating_mode',s.operating_mode,
    'created_at',s.created_at,'members',(select count(*) from public.members m where m.shop_id=s.id),
    'plan_code',sub.plan_code,'subscription_status',sub.status
   ) order by s.created_at desc)
   from public.shops s left join lateral (
    select ss.plan_code,ss.status from public.shop_subscriptions ss
    where ss.shop_id=s.id order by ss.created_at desc limit 1
   ) sub on true),'[]'::jsonb)
 ) into result;
 return result;
end;
$$;
revoke all on function public.get_platform_admin_overview() from public, anon;
grant execute on function public.get_platform_admin_overview() to authenticated;
