# Deutsch mit Emad

تطبيق تعلّم الألماني من A1 لـ B2: ٤٢٥ وحدة (دروس + اختبارات) بالصوت، واجهة إنجليزي/عربي/ألماني.

**سورس الويب (web/) مش موجود في الريبو ده.** المرجع الوحيد للنسخة الشغالة هو الباندل المنشور على https://dme-course.pages.dev، ورقم نسخته في `https://dme-course.pages.dev/version.txt`. اللي في الريبو هو برنامج الأندرويد (الغلاف) وسكربت بنائه والـAPK المنشور، مش كود الموقع نفسه.

## إيه البرنامج

- تطبيق أندرويد صغير بيفتح الكورس من الموقع الرسمي: https://dme-course.pages.dev
- المحتوى بيتحدّث لوحده كل مرة يتفتح والنت شغال، فمش محتاج تنزّل نسخة جديدة عشان درس جديد.
- بعد أول فتح بيشتغل أوفلاين (هيكل التطبيق متخزّن)، والصوت بيتنزّل درس درس من جوه التطبيق.
- مفيش أي بيانات طلبة ولا أسعار ولا حسابات. كل واحد بيكتب اسمه أول مرة، وتقدمه بيتخزن على تليفونه بس.

## إزاي تبني الـAPK

محتاج JDK 17 و Android SDK فيه `build-tools;34.0.0` و `platforms;android-34`.

```bash
export ANDROID_HOME=/path/to/android-sdk
export KEYSTORE=/path/to/release.jks      # مفتاح التوقيع، مش موجود في الريبو
export KS_PASS_FILE=/path/to/pass.txt     # ملف فيه كلمة سر المفتاح
./android/build.sh
```

الناتج: `build/DeutschMitEmad-1.0.apk`. لو غيّرت رقم النسخة، غيّره في `android/app/src/main/AndroidManifest.xml` وفي `android/build.sh` وفي `release/latest.json`.

التوقيع لازم يكون بنفس المفتاح في كل نسخة، وإلا الأندرويد هيرفض التحديث فوق النسخة القديمة. المفتاح بيتحفظ بره الريبو.

## إزاي تنشر

1. **الموقع (المحتوى):** المشروع على Cloudflare Pages باسم `dme-course`. النشر بـ:
   ```bash
   npx wrangler@3 pages deploy <build-dir> --project-name dme-course --branch main
   ```
   بعد النشر، `https://dme-course.pages.dev/version.txt` بيرجّع رقم النسخة.
2. **الـAPK:** ارفع الملف على GitHub Releases في نفس الريبو، وحدّث `release/latest.json` (النسخة + sha256 + حجم الملف).
3. **صفحة التنزيل:** https://dme-apk.pages.dev — فيها زر تنزيل بيشاور على آخر APK، و`latest.json` جنبه.

## الريبو

- `android/` — مشروع الأندرويد (WebView بسيط + سكربت البناء).
- `release/` — آخر APK منشور و`latest.json`.
- `web/` — مش موجود. سورس الموقع (React + TypeScript) مش في الريبو، والمرجع هو الباندل المنشور على https://dme-course.pages.dev. لو رجع السورس يومًا، بيتضاف هنا ويبقى هو المرجع بدل الباندل.

## ملاحظات

- الألماني في الكورس مكتوب آليًا، ومفيش مراجعة بشرية.
- الصوت مولّد كذلك.
- التطبيق مش امتحان ولا شهادة، والأرقام مش ادعاء استعداد لامتحان.
