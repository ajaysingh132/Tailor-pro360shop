-- Ekant Tailor Pro 360: measurement, order delivery and payment workflow
-- Applied directly to Supabase on 2026-12-22; this file records the deployed schema/functions.

alter table public.orders
  add column if not exists delivery_method text not null default 'store_pickup',
  add column if not exists delivery_address text,
  add column if not exists delivery_fee numeric(12,2) not null default 0;

alter table public.orders drop constraint if exists orders_delivery_method_check;
alter table public.orders add constraint orders_delivery_method_check
  check (delivery_method in ('store_pickup','local_delivery'));
alter table public.orders drop constraint if exists orders_delivery_fee_nonnegative;
alter table public.orders add constraint orders_delivery_fee_nonnegative
  check (delivery_fee >= 0);
alter table public.orders drop constraint if exists orders_delivery_address_check;
alter table public.orders add constraint orders_delivery_address_check
  check (delivery_method <> 'local_delivery' or nullif(trim(delivery_address),'') is not null);

create or replace function public.create_order_with_delivery(
  p_id uuid, p_shop uuid, p_customer uuid, p_measurement uuid,
  p_garment text, p_qty integer, p_due date, p_total numeric,
  p_desc text default null, p_urgent boolean default false,
  p_delivery_method text default 'store_pickup',
  p_delivery_address text default null, p_delivery_fee numeric default 0
) returns uuid
language plpgsql security invoker set search_path = ''
as $function$
begin
  if auth.uid() is null
     or not coalesce(public.has_role(p_shop, array['owner','admin']::public.app_role[]), false) then
    raise exception 'केवल दुकान Owner/Admin ऑर्डर दर्ज कर सकते हैं';
  end if;
  if p_qty is null or p_qty < 1 then raise exception 'ऑर्डर की मात्रा कम से कम 1 होनी चाहिए'; end if;
  if p_total is null or p_total < 0 then raise exception 'ऑर्डर की कीमत शून्य या उससे अधिक होनी चाहिए'; end if;
  if p_delivery_method not in ('store_pickup','local_delivery') then raise exception 'डिलीवरी विकल्प मान्य नहीं है'; end if;
  if p_delivery_fee is null or p_delivery_fee < 0 then raise exception 'डिलीवरी शुल्क शून्य या उससे अधिक होना चाहिए'; end if;
  if p_delivery_method = 'local_delivery' and nullif(trim(p_delivery_address),'') is null then
    raise exception 'होम डिलीवरी के लिए पूरा पता आवश्यक है';
  end if;
  if p_delivery_method = 'store_pickup' then p_delivery_fee := 0; p_delivery_address := null; end if;
  perform public.create_order(p_id,p_shop,p_customer,p_measurement,p_garment,p_qty,p_due,p_total+p_delivery_fee,p_desc,p_urgent);
  update public.orders set delivery_method=p_delivery_method, delivery_address=p_delivery_address, delivery_fee=p_delivery_fee
  where id=p_id and shop_id=p_shop;
  return p_id;
end
$function$;
revoke all on function public.create_order_with_delivery(uuid,uuid,uuid,uuid,text,integer,date,numeric,text,boolean,text,text,numeric) from public, anon;
grant execute on function public.create_order_with_delivery(uuid,uuid,uuid,uuid,text,integer,date,numeric,text,boolean,text,text,numeric) to authenticated;

create or replace function public.record_order_payment(p_order_id uuid, p_amount numeric, p_note text default null)
returns uuid language plpgsql security invoker set search_path = ''
as $function$
declare
  o public.orders;
  total_due numeric;
  already_paid numeric;
  payment_id uuid := gen_random_uuid();
begin
  if auth.uid() is null then raise exception 'लॉगिन आवश्यक है'; end if;
  if p_amount is null or p_amount <= 0 then raise exception 'भुगतान राशि शून्य से अधिक होनी चाहिए'; end if;
  select * into o from public.orders where id=p_order_id;
  if o.id is null or not coalesce(public.has_role(o.shop_id,array['owner','admin','manager','accountant']::public.app_role[]),false) then
    raise exception 'इस ऑर्डर का भुगतान दर्ज करने की अनुमति नहीं है';
  end if;
  perform pg_advisory_xact_lock(hashtextextended(p_order_id::text,0));
  select total into total_due from public.order_amounts where order_id=p_order_id and shop_id=o.shop_id;
  if total_due is null then raise exception 'ऑर्डर की कुल कीमत उपलब्ध नहीं है'; end if;
  select coalesce(sum(amount),0) into already_paid from public.payments where order_id=p_order_id and shop_id=o.shop_id;
  if already_paid+p_amount>total_due then
    raise exception 'यह भुगतान शेष राशि से अधिक है। शेष राशि: ₹%',round(total_due-already_paid,2);
  end if;
  insert into public.payments(id,shop_id,order_id,amount,note,created_by)
  values(payment_id,o.shop_id,p_order_id,p_amount,nullif(trim(p_note),''),auth.uid());
  return payment_id;
end
$function$;
revoke all on function public.record_order_payment(uuid,numeric,text) from public, anon;
grant execute on function public.record_order_payment(uuid,numeric,text) to authenticated;

create or replace function public.enforce_payment_not_over_total()
returns trigger language plpgsql security invoker set search_path = ''
as $function$
declare total_due numeric; already_paid numeric;
begin
  if new.amount is null or new.amount <= 0 then raise exception 'भुगतान राशि शून्य से अधिक होनी चाहिए'; end if;
  perform pg_advisory_xact_lock(hashtextextended(new.order_id::text,0));
  select total into total_due from public.order_amounts where order_id=new.order_id and shop_id=new.shop_id;
  if total_due is null then raise exception 'ऑर्डर की कुल कीमत उपलब्ध नहीं है'; end if;
  select coalesce(sum(amount),0) into already_paid from public.payments where order_id=new.order_id and shop_id=new.shop_id;
  if already_paid+new.amount>total_due then raise exception 'भुगतान शेष राशि से अधिक है। शेष राशि: ₹%',round(total_due-already_paid,2); end if;
  return new;
end
$function$;
drop trigger if exists payments_enforce_not_over_total on public.payments;
create trigger payments_enforce_not_over_total before insert on public.payments
for each row execute function public.enforce_payment_not_over_total();

create or replace function public.accept_storefront_order(p_storefront_order_id uuid)
returns uuid language plpgsql security invoker set search_path = ''
as $function$
declare
  v_request public.storefront_orders%rowtype;
  v_customer_id uuid;
  v_erp_order_id uuid;
  v_order_no bigint;
  v_due date;
  v_description text;
begin
  if auth.uid() is null then raise exception 'लॉगिन आवश्यक है'; end if;
  select * into v_request from public.storefront_orders where id=p_storefront_order_id for update;
  if v_request.id is null then raise exception 'ग्राहक अनुरोध नहीं मिला'; end if;
  if not coalesce(public.has_role(v_request.shop_id,array['owner','admin']::public.app_role[]),false) then
    raise exception 'केवल दुकान मालिक या एडमिन अनुरोध स्वीकार कर सकता है';
  end if;
  if v_request.erp_order_id is not null then return v_request.erp_order_id; end if;
  if v_request.order_status <> 'new' then raise exception 'यह अनुरोध अब नया नहीं है'; end if;
  select c.id into v_customer_id from public.customers c
  where c.shop_id=v_request.shop_id and c.phone=v_request.customer_phone order by c.created_at asc limit 1;
  if v_customer_id is null then
    insert into public.customers(shop_id,name,phone,address,note)
    values(v_request.shop_id,v_request.customer_name,v_request.customer_phone,
      case when v_request.delivery_method='local_home_delivery' then v_request.delivery_address else null end,
      'वेबसाइट अनुरोध से बनाया गया ग्राहक')
    returning id into v_customer_id;
  end if;
  v_erp_order_id:=gen_random_uuid();
  v_order_no:=public.next_doc_no(v_request.shop_id,'ORD');
  v_due:=coalesce(v_request.requested_date,current_date+7);
  v_description:='वेबसाइट अनुरोध #'||v_request.id::text
    || E'\\nडिलीवरी: '||case when v_request.delivery_method='store_pickup' then 'दुकान से प्राप्त करें' else 'स्थानीय होम डिलीवरी' end
    || case when v_request.delivery_method='local_home_delivery' then E'\\nपता: '||coalesce(v_request.delivery_address,'') else '' end
    || case when nullif(trim(coalesce(v_request.customer_note,'')),'') is not null then E'\\nग्राहक टिप्पणी: '||v_request.customer_note else '' end;
  insert into public.orders(id,order_no,shop_id,customer_id,garment,qty,description,due_date,urgent,stage,delivery_method,delivery_address,delivery_fee)
  values(v_erp_order_id,v_order_no,v_request.shop_id,v_customer_id,left(v_request.item_description,160),v_request.quantity,v_description,v_due,false,0,
    case when v_request.delivery_method='local_home_delivery' then 'local_delivery' else 'store_pickup' end,
    case when v_request.delivery_method='local_home_delivery' then v_request.delivery_address else null end,
    coalesce(v_request.delivery_fee,0));
  insert into public.order_amounts(order_id,shop_id,total) values(v_erp_order_id,v_request.shop_id,0);
  update public.storefront_orders set erp_order_id=v_erp_order_id,order_status='accepted',updated_at=now() where id=v_request.id;
  return v_erp_order_id;
end;
$function$;
revoke all on function public.accept_storefront_order(uuid) from public, anon;
grant execute on function public.accept_storefront_order(uuid) to authenticated;
