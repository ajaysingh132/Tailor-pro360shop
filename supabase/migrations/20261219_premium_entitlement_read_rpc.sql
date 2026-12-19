create or replace function public.get_shop_entitlement(p_shop_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_sub record;
  v_features jsonb := '{}'::jsonb;
  v_now timestamptz := now();
begin
  if auth.uid() is null
     or not public.has_role(p_shop_id, array['owner','admin']::public.app_role[]) then
    raise exception 'Not authorized to view subscription entitlement';
  end if;

  select s.plan_code, s.status, s.starts_at, s.ends_at, p.features
    into v_sub
  from public.shop_subscriptions s
  left join public.plan_catalog p on p.plan_code = s.plan_code
  where s.shop_id = p_shop_id
  order by s.created_at desc
  limit 1;

  if not found then
    return jsonb_build_object(
      'is_premium', false, 'plan_code', null, 'status', 'not_subscribed',
      'starts_at', null, 'ends_at', null, 'features', v_features
    );
  end if;

  v_features := coalesce(v_sub.features, '{}'::jsonb);
  return jsonb_build_object(
    'is_premium',
      v_sub.status in ('active','trial')
      and (v_sub.starts_at is null or v_sub.starts_at <= v_now)
      and (v_sub.ends_at is null or v_sub.ends_at > v_now),
    'plan_code', v_sub.plan_code, 'status', v_sub.status,
    'starts_at', v_sub.starts_at, 'ends_at', v_sub.ends_at,
    'features', v_features
  );
end;
$$;

revoke all on function public.get_shop_entitlement(uuid) from public, anon;
grant execute on function public.get_shop_entitlement(uuid) to authenticated;
