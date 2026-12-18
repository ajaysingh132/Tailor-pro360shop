# TAILORPRO 360

हिंदी, मोबाइल-प्रथम Tailoring Shop + Garment Production ERP का स्वतंत्र PWA प्रारंभिक संस्करण।

## शामिल मॉड्यूल
- Supabase ईमेल/पासवर्ड साइन-अप और लॉगिन
- व्यवसाय पंजीकरण
- ग्राहक रिकॉर्ड और डिजिटल माप
- ऑर्डर निर्माण और उत्पादन चरण ट्रैकिंग
- भुगतान रिकॉर्ड
- PWA manifest और सीमित offline app-shell cache

## GitHub Pages प्रकाशित करना
पहली बार GitHub Pages चालू करने के लिए Repository Settings → Pages → Build and deployment → Source में **GitHub Actions** चुनें। यह एक बार का repository-admin कार्य है; connected GitHub automation को Pages site बनाने की अनुमति नहीं मिली। इसके बाद main branch पर अगला commit स्वतः deploy होगा। संभावित URL: https://ajaysingh132.github.io/Tailor-pro360shop/

## डेटाबेस और सुरक्षा
मौजूदा Supabase प्रोजेक्ट bnwmnltegnwwdrxeeang से कनेक्शन कॉन्फ़िगर है। Frontend में केवल publishable key है; service-role key ब्राउज़र में कभी न रखें। यह कोड नया database नहीं बनाता और मौजूदा डेटा नहीं हटाता।

## सीमाएँ
यह शुरुआती MVP है, पूर्ण production ERP नहीं। लाइव उपयोग से पहले वास्तविक Supabase schema, RPC signatures और RLS policies के साथ प्रत्येक workflow का परीक्षण आवश्यक है। Inventory, BOM, batch production, payroll, विस्तृत accounting, invoice/thermal printing, exports, backup/restore और offline write queue/sync अभी शामिल नहीं हैं। Offline स्थिति में cache केवल सीमित shell/read support देता है; नए रिकॉर्ड offline सहेजने का दावा नहीं है।
