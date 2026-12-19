create or replace function public.submit_business_verification(
  p_shop_id uuid,
  p_registration_type text,
  p_legal_business_name text,
  p_registration_number text,
  p_contact_mobile text,
  p_gst_applicable boolean,
  p_gstin text
)
returns text
language plpgsql
security definer
set search_path to ''
as $function$
declare
  v_mobile text := regexp_replace(coalesce(p_contact_mobile,''), '[^0-9]', '', 'g');
  v_gstin text := upper(regexp_replace(coalesce(p_gstin,''), '\s', '', 'g'));
  v_name text := nullif(trim(coalesce(p_legal_business_name,'')), '');
begin
  if auth.uid() is null then raise exception 'लॉगिन आवश्यक है'; end if;
  if not coalesce(public.has_role(p_shop_id, array['owner','admin']::public.app_role[]), false) then
    raise exception 'केवल दुकान मालिक या प्रशासक आवेदन जमा कर सकता है';
  end if;
  if p_registration_type not in ('unregistered','proprietorship','partnership','llp','company','cooperative','other') then
    raise exception 'व्यवसाय का पंजीकरण प्रकार सही चुनें';
  end if;
  if v_name is null or length(v_name) < 2 then raise exception 'व्यवसाय का कानूनी नाम दर्ज करें'; end if;
  if v_mobile !~ '^[0-9]{10}$' then raise exception '10 अंकों का मोबाइल नंबर दर्ज करें'; end if;
  if coalesce(p_gst_applicable,false) and v_gstin !~ '^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z][0-9A-Z]Z[0-9A-Z]$' then
    raise exception 'मान्य 15 अंकों का GSTIN दर्ज करें';
  end if;
  insert into public.business_verifications (
    shop_id, registration_type, legal_business_name, business_registration_number,
    contact_mobile, gst_applicable, gstin, verification_status,
    mobile_verified_at, gstin_verified_at, verified_by, verified_at,
    verification_note, updated_at
  ) values (
    p_shop_id, p_registration_type, v_name, nullif(trim(coalesce(p_registration_number,'')), ''),
    v_mobile, coalesce(p_gst_applicable,false), case when coalesce(p_gst_applicable,false) then v_gstin else null end,
    'pending', null, null, null, null, 'आवेदन प्राप्त; मोबाइल OTP और दस्तावेज़ सत्यापन लंबित।', now()
  )
  on conflict (shop_id) do update set
    registration_type=excluded.registration_type,
    legal_business_name=excluded.legal_business_name,
    business_registration_number=excluded.business_registration_number,
    contact_mobile=excluded.contact_mobile,
    gst_applicable=excluded.gst_applicable,
    gstin=excluded.gstin,
    verification_status='pending',
    mobile_verified_at=null,
    gstin_verified_at=null,
    verified_by=null,
    verified_at=null,
    verification_note='आवेदन पुनः जमा; मोबाइल OTP और दस्तावेज़ सत्यापन लंबित।',
    updated_at=now();
  return 'pending';
end
$function$;
revoke all on function public.submit_business_verification(uuid,text,text,text,text,boolean,text) from public, anon;
grant execute on function public.submit_business_verification(uuid,text,text,text,text,boolean,text) to authenticated;