# TAILORPRO 360

**Canonical repository:** https://github.com/ajaysingh132/Tailor-pro360shop

हिंदी, मोबाइल-प्रथम Tailoring Shop + Garment Production ERP का PWA प्रारंभिक संस्करण।

## एकीकृत स्रोत
यह repository मूल `tailorpro360` और बाद के `Tailor-pro360shop` कार्य को एक जगह समेकित करती है:
- वर्तमान application: `index.html` (नवीनतम कार्यशील विकास आधार)
- मूल backend API specification: `docs/BACKEND_API_SPECIFICATION.md`
- पुराना prototype संदर्भ हेतु: `archive/legacy-prototype/index.html`
- Consolidation और verification विवरण: `docs/REPOSITORY_VERIFICATION.md`

पुरानी prototype फ़ाइल archive में है; उसे root `index.html` के ऊपर कॉपी न करें।

## शामिल MVP मॉड्यूल
- Supabase ईमेल/पासवर्ड साइन-अप और लॉगिन
- व्यवसाय पंजीकरण
- ग्राहक रिकॉर्ड और डिजिटल माप
- ऑर्डर निर्माण और उत्पादन चरण ट्रैकिंग
- भुगतान रिकॉर्ड
- PWA manifest और सीमित offline app-shell cache

## GitHub Pages
पहली बार GitHub Pages चालू करने के लिए Repository Settings → Pages → Build and deployment → Source में **GitHub Actions** चुनें। इसके बाद `main` पर commit deployment workflow चलाता है।

संभावित URL: https://ajaysingh132.github.io/Tailor-pro360shop/

## Supabase और सुरक्षा
मौजूदा Supabase project से कनेक्शन कॉन्फ़िगर है। Frontend में केवल publishable key रखें; service-role key ब्राउज़र या GitHub repository में कभी न रखें। यह repository मौजूदा database डेटा को हटाने या नया database बनाने का प्रयास नहीं करती।

## वर्तमान सीमाएँ
यह MVP है, पूर्ण production ERP नहीं। Inventory, BOM, batch production, payroll, विस्तृत accounting, GST billing, invoice/thermal printing, exports, backup/restore और offline write queue/sync अभी पूर्ण रूप से लागू नहीं हैं। Offline cache को offline data-entry/sync न समझें। विस्तृत सीमाएँ और परीक्षण शर्तें `docs/REPOSITORY_VERIFICATION.md` में हैं।


## Android पर ऐप इंस्टॉल करना
1. Android फोन में Chrome से https://ajaysingh132.github.io/Tailor-pro360shop/ खोलें।
2. शीर्ष पर ऐप इंस्टॉल करें चुनें। यदि ब्राउज़र इंस्टॉल संकेत न दिखाए तो Chrome ⋮ → Install app / Add to Home screen चुनें।
3. इंस्टॉल होने के बाद ऐप फोन के ऐप ड्रॉअर में दिखेगा।

यह अभी installable PWA है, अलग APK/AAB पैकेज नहीं। Android APK/AAB के लिए Trusted Web Activity, Digital Asset Links और सुरक्षित signing key की अलग प्रक्रिया आवश्यक है।

## Premium सेवा ढाँचा
Premium सेवा केंद्र में OTP/KYC, GST, ऑनलाइन भुगतान, फैक्ट्री वर्कफ़्लो, QR/बारकोड, संदेश, रिपोर्ट, बैकअप और उन्नत HR मॉड्यूल सूचीबद्ध हैं। बाहरी प्रदाता API और संवेदनशील ऑपरेशनों का server-side enforcement पूरा होने तक इन्हें उपलब्ध/सक्रिय नहीं माना जाएगा। सदस्यता entitlement पढ़ने के लिए get_shop_entitlement RPC जोड़ा गया है।
