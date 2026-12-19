-- TAILORPRO 360: require verified business identity before GST invoice creation
-- Existing shops are unaffected unless GST is enabled; no GST-enabled shops or invoices existed at deployment.
create or replace function public.create_invoice(
  p_id uuid,
  p_order uuid,
  p_rate numeric,
  p_buyer_gstin text,
  p_pos text
)
returns uuid
language plpgsql
security definer
set search_path to ''
as $function$
declare
  o public.orders;
  t numeric;
  st public.shop_settings;
  c public.customers;
  v public.business_verifications;
  r numeric;
  tx numeric;
  tax numeric;
  cg numeric := 0;
  sg numeric := 0;
  ig numeric := 0;
  d date := (now() at time zone 'Asia/Kolkata')::date;
  fy text;
  no text;
begin
  select * into o from public.orders where id = p_order;
  if o.id is null or not coalesce(public.has_role(o.shop_id, '{owner,admin,manager,accountant}'::public.app_role[]), false) then
    raise exception 'अनुमति नहीं है';
  end if;

  if exists (select 1 from public.invoices where id = p_id and shop_id = o.shop_id) then
    return p_id;
  end if;

  select total into t from public.order_amounts where order_id = o.id;
  if t is null or t < 0 then
    raise exception 'ऑर्डर की राशि उपलब्ध नहीं है';
  end if;

  select * into st from public.shop_settings where shop_id = o.shop_id;
  if st.shop_id is null then
    raise exception 'पहले सेटिंग में दुकान की जानकारी भरें';
  end if;

  if st.gst_enabled then
    select * into v from public.business_verifications where shop_id = o.shop_id;
    if not found
       or v.verification_status <> 'verified'
       or v.verified_at is null
       or v.registration_type = 'unregistered'
       or nullif(trim(v.legal_business_name), '') is null
       or v.mobile_verified_at is null
       or v.gst_applicable is not true
       or v.gstin_verified_at is null
       or v.gstin is null
       or v.gstin <> st.gstin then
      raise exception 'GST इनवॉइस के लिए व्यवसाय पंजीकरण, मोबाइल OTP और GSTIN सत्यापन आवश्यक है';
    end if;
    if p_rate is null or p_rate < 0 or p_rate > 40 then
      raise exception 'मान्य GST दर दर्ज करें';
    end if;
    if st.gstin is null then
      raise exception 'GST चालू है पर सत्यापित GSTIN उपलब्ध नहीं है';
    end if;
  end if;

  select * into c from public.customers where id = o.customer_id;
  r := case when st.gst_enabled then p_rate else 0 end;
  tx := round(t / (1 + r / 100), 2);
  tax := t - tx;
  if r > 0 then
    if coalesce(p_pos, st.state_code) = st.state_code then
      cg := round(tax / 2, 2);
      sg := tax - cg;
    else
      ig := tax;
    end if;
  end if;

  fy := case
    when extract(month from d) >= 4
      then extract(year from d)::int || '-' || right((extract(year from d)::int + 1)::text, 2)
    else (extract(year from d)::int - 1) || '-' || right(extract(year from d)::int::text, 2)
  end;
  no := st.invoice_prefix || '/' || fy || '/' ||
        lpad(public.next_doc_no(o.shop_id, 'INV/' || fy)::text, 4, '0');

  insert into public.invoices (
    id, shop_id, order_id, invoice_no, issued_on, seller_name, seller_gstin,
    seller_address, buyer_name, buyer_phone, buyer_gstin, place_of_supply,
    description, gst_rate, taxable, cgst, sgst, igst, total
  )
  values (
    p_id, o.shop_id, o.id, no, d, st.legal_name, st.gstin, st.address,
    c.name, c.phone, nullif(p_buyer_gstin, ''), coalesce(p_pos, st.state_code),
    o.garment || ' × ' || o.qty || coalesce(' ' || o.description, ''),
    r, tx, cg, sg, ig, t
  );
  return p_id;
end
$function$;

revoke all on function public.create_invoice(uuid, uuid, numeric, text, text) from public, anon;
grant execute on function public.create_invoice(uuid, uuid, numeric, text, text) to authenticated;
