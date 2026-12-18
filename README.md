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
