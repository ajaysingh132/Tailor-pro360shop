-- Convert an accepted public storefront request into a real ERP customer and order.
alter table public.storefront_orders
  add column if not exists erp_order_id uuid;

do $$ begin
  if not exists (select 1 from pg_constraint where conname='storefront_orders_shop_erp_order_fk') then
    alter table public.storefront_orders
      add constraint storefront_orders_shop_erp_order_fk
      foreign key (shop_id, erp_order_id) references public.orders(shop_id, id);
  end if;
end $$;

create or replace function public.accept_storefront_order(p_storefront_order_id uuid)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_request public.storefront_orders%rowtype;
  v_customer_id uuid;
  v_erp_order_id uuid;
  v_order_no bigint;
  v_due date;
  v_description text;
begin
  if auth.uid() is null then raise exception 'लॉगिन आवश्यक है'; end if;

  select * into v_request from public.storefront_orders
  where id = p_storefront_order_id for update;

  if v_request.id is null then raise exception 'ग्राहक अनुरोध नहीं मिला'; end if;
  if not coalesce(public.has_role(v_request.shop_id, array['owner','admin']::public.app_role[]), false) then
    raise exception 'केवल दुकान मालिक या एडमिन अनुरोध स्वीकार कर सकता है';
  end if;
  if v_request.erp_order_id is not null then return v_request.erp_order_id; end if;
  if v_request.order_status <> 'new' then raise exception 'यह अनुरोध अब नया नहीं है'; end if;

  select c.id into v_customer_id from public.customers c
  where c.shop_id = v_request.shop_id and c.phone = v_request.customer_phone
  order by c.created_at asc limit 1;

  if v_customer_id is null then
    insert into public.customers(shop_id,name,phone,address,note)
    values (v_request.shop_id,v_request.customer_name,v_request.customer_phone,
      case when v_request.delivery_method='local_home_delivery' then v_request.delivery_address else null end,
      'वेबसाइट अनुरोध से बनाया गया ग्राहक')
    returning id into v_customer_id;
  end if;

  v_erp_order_id := gen_random_uuid();
  v_order_no := public.next_doc_no(v_request.shop_id, 'ORD');
  v_due := coalesce(v_request.requested_date, current_date + 7);
  v_description := 'वेबसाइट अनुरोध #' || v_request.id::text
    || E'\nडिलीवरी: ' || case when v_request.delivery_method='store_pickup' then 'दुकान से प्राप्त करें' else 'स्थानीय होम डिलीवरी' end
    || case when v_request.delivery_method='local_home_delivery' then E'\nपता: ' || coalesce(v_request.delivery_address,'') else '' end
    || case when nullif(trim(coalesce(v_request.customer_note,'')),'') is not null then E'\nग्राहक टिप्पणी: ' || v_request.customer_note else '' end;

  insert into public.orders(id,order_no,shop_id,customer_id,garment,qty,description,due_date,urgent,stage)
  values (v_erp_order_id,v_order_no,v_request.shop_id,v_customer_id,
    left(v_request.item_description,160),v_request.quantity,v_description,v_due,false,0);
  insert into public.order_amounts(order_id,shop_id,total) values (v_erp_order_id,v_request.shop_id,0);
  update public.storefront_orders set erp_order_id=v_erp_order_id,order_status='accepted',updated_at=now()
  where id=v_request.id;
  return v_erp_order_id;
end;
$$;

revoke all on function public.accept_storefront_order(uuid) from public, anon;
grant execute on function public.accept_storefront_order(uuid) to authenticated;
