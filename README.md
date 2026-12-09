# همه‌چی‌دان | Hamechidan

**دایرةالمعارف نوجوان**

دانشنامهٔ پرسش‌وپاسخ فارسی، آفلاین و مناسب نوجوانان ۱۲ تا ۱۷ سال؛ با یک کدبیس Flutter برای Android و وب/PWA.

## وضعیت
نسخهٔ محتوایی اولیه شامل ۸ دسته و ۴۰ پرسش‌وپاسخ فارسی است. خانه، دسته‌ها، جست‌وجو، صفحهٔ پاسخ، علاقه‌مندی‌های پایدار، تاریخچهٔ مطالعه، اشتراک‌گذاری پاسخ و تنظیم پوستهٔ روشن/تاریک پیاده‌سازی شده‌اند.

## فناوری‌ها
- Flutter / Dart، Material 3 و RTL
- Riverpod، go_router و Hive
- فونت Vazirmatn به‌صورت محلی و با مجوز SIL Open Font License
- محتوای JSON محلی؛ لایهٔ Repository برای منبع دادهٔ قابل‌تعویض
- GitHub Actions برای بررسی، تست و ساخت APK و Web

## تنظیم نام و شناسه‌ها
تنها مرجع تنظیمات هویتی برنامه فایل `config/app_config.json` است. برای همگام‌سازی فایل Dart، شناسهٔ Android، عنوان وب و manifest وب اجرا کنید:

```bash
python3 tool/sync_app_config.py
```

فایل `lib/app/app_config.dart` تولیدشده است؛ تغییر مستقیم آن را انجام ندهید.

## اجرای محلی

پیش‌نیازها: Flutter stable، Dart همراه Flutter و Python 3.

```bash
flutter create --platforms=android,web --org app --project-name hamechidan --no-pub .
python3 tool/sync_app_config.py
flutter pub get
flutter run
```

## ساخت خروجی‌ها

```bash
flutter build apk --release
flutter build web --release --base-href "/hamechidan/" --pwa-strategy=offline-first
```

APK پیش‌فرض Flutter با کلید debug امضا می‌شود و برای انتشار نهایی فروشگاهی مناسب نیست. برای امضای اختصاصی، یک keystore بسازید و مقادیر امن را در GitHub Actions Secrets نگه دارید؛ فایل keystore و گذرواژه‌ها را هرگز commit نکنید.

## نصب روی iPhone
پس از انتشار نسخهٔ وب روی HTTPS، صفحه را در Safari باز کنید، Share را بزنید و **Add to Home Screen** را انتخاب کنید. وب‌اپ برای استفادهٔ آفلاین از cache استفاده می‌کند؛ رفتار نصب و cache باید روی نسخه‌های واقعی iOS آزمایش شود.

## GitHub Actions
- هر push به `main` و هر Pull Request: analyze، test، ساخت APK و Web و بارگذاری artifact.
- هر tag با الگوی `v*`: ساخت APK و انتشار در GitHub Releases.
- انتشار خودکار GitHub Pages در workflow جداگانه است. در تنظیمات مخزن، بخش **Settings → Pages → Build and deployment → Source** را روی **GitHub Actions** قرار دهید.

## افزودن محتوا
محتوای پرسش‌وپاسخ در `assets/content/` به شکل JSON نگهداری می‌شود. اسکریپت `python3 tool/validate_content.py` تعداد دسته‌ها، پرسش‌ها، شناسه‌های یکتا و ارجاع‌های پرسش‌های مرتبط را بررسی می‌کند. آزمون‌های Flutter نیز نرمال‌سازی جست‌وجوی فارسی و ساختار محتوای آفلاین را پوشش می‌دهند.

---

# English

Hamechidan is an offline-first Persian Q&A encyclopedia for teenagers aged 12–17, built with Flutter for Android and installable web/PWA.

The app identity is centrally configured in `config/app_config.json`. Run `python3 tool/sync_app_config.py` after changing the app name, tagline, Android application ID, or web title.

Local setup requires Flutter stable, Dart, and Python 3. See the commands above. The default CI APK uses Flutter's debug signing unless a release keystore is configured through GitHub Actions Secrets.
