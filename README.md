# همه‌چی‌دان | Hamechidan

**دایرةالمعارف نوجوان**

بازی دانستنی‌ها و دانشنامهٔ پرسش‌وپاسخ فارسی، آفلاین و مناسب نوجوانان ۱۲ تا ۱۷ سال؛ با یک کدبیس Flutter برای Android و وب/PWA.

## بازی دانستنی‌ها 🦉
از نسخهٔ ۱٫۰٫۰، همه‌چی‌دان یک **بازی چهارگزینه‌ای** است که دانشنامه را هم در دل خود دارد:

- **۸ دنیا** (دسته‌های دانشنامه) و در هر دنیا **۴ مرحله**: سه مرحلهٔ ۵ پرسشی و یک «چالش استاد» ۸ پرسشی؛ روی‌هم **۳۲ مرحله** و **۱۲۰ پرسش**.
- هر پرسش ۴ گزینه دارد و ترتیب گزینه‌ها هر بار عوض می‌شود. پس از هر پاسخ، توضیح «می‌دانستی؟» از دانشنامه نمایش داده می‌شود.
- **زمان‌سنج**: ۲۰ ثانیه برای هر پرسش (۱۵ ثانیه در چالش استاد).
- **جان‌ها**: ۳ جان در هر مرحله؛ پاسخ نادرست یا تمام شدن زمان یک جان کم می‌کند.
- **امتیاز**: هر پاسخ درست = ۱۰۰ + ۵ × ثانیه‌های باقی‌مانده، ضربدر ضریب زنجیره (۳ پاسخ درست پیاپی ×۱٫۵ و ۵ پاسخ پیاپی ×۲).
- **ستاره‌ها**: ۶۰٪ پاسخ درست = ۱ ستاره، ۸۰٪ = ۲ ستاره، ۱۰۰٪ با میانگین زمان کمتر از نصف زمان‌سنج = ۳ ستاره. کمتر از ۶۰٪ یا تمام شدن جان‌ها یعنی باخت.
- **باز شدن مراحل**: هر مرحله با گرفتن دست‌کم یک ستاره در مرحلهٔ قبل باز می‌شود؛ دنیای nام به ۴ × (n−۱) ستاره نیاز دارد.
- **کمک ۵۰:۵۰** یک بار در هر مرحله.
- پیشرفت، بهترین امتیاز، ستاره‌ها و آمار در Hive ذخیره می‌شوند.
- صفحهٔ آغاز متحرک، نقشهٔ مراحل، بازخورد متحرک پاسخ درست/نادرست، لرزش (Haptic)، صدای سیستمی، انیمیشن ستاره‌ها و کاغذرنگی در صفحهٔ نتیجه.
- **کتابخانهٔ دانش**: همهٔ پرسش‌وپاسخ‌ها با جست‌وجو، ذخیره و اشتراک‌گذاری همچنان در دسترس است.

### هویت بصری
- شخصیت جغد «همه‌چی‌دان» با چهار حالت: شاد، در حال فکر، دلداری و جشن (`assets/images/owl_*.png`).
- نشان بازی در `assets/images/logo.png` و آیکن در `assets/images/app_icon.png`.
- آیکن‌های لانچر Android، صفحهٔ آغاز بومی Android (از جمله Android 12+) و آیکن‌های وب در پوشهٔ `branding/` نگهداری می‌شوند و اسکریپت `tool/sync_app_config.py` آن‌ها را پس از `flutter create` روی پوشه‌های تولیدشده کپی می‌کند.

## ساختار کد
- `lib/features/game/`: مدل‌ها و ساخت مراحل (`game_models.dart`)، قوانین امتیاز و ستاره (`scoring.dart`)، ذخیرهٔ پیشرفت (`progress.dart`) و صفحه‌ها (آغاز، خانه، نقشه، پرسش، نتیجه).
- `lib/features/encyclopedia/`: کتابخانهٔ دانش.
- محتوای هر پرسش در `assets/content/encyclopedia_fa.json` یک بخش `quiz` دارد: `prompt`، `correct` و سه گزینهٔ `wrong`.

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
- هر tag با الگوی `v*`: بررسی محتوا، تست، ساخت APK و انتشار `app-release.apk` در GitHub Releases.
- انتشار خودکار GitHub Pages در workflow جداگانه است. در تنظیمات مخزن، بخش **Settings → Pages → Build and deployment → Source** را روی **GitHub Actions** قرار دهید.

## افزودن محتوا
محتوای پرسش‌وپاسخ در `assets/content/` به شکل JSON نگهداری می‌شود. هر دسته ۱۵ پرسش دارد که به‌ترتیب به سه مرحلهٔ ۵تایی تقسیم می‌شوند. اسکریپت `python3 tool/validate_content.py` تعداد دسته‌ها، پرسش‌ها، شناسه‌های یکتا، گزینه‌های چهارگانهٔ بدون تکرار و ارجاع‌های پرسش‌های مرتبط را بررسی می‌کند. آزمون‌های Flutter نیز نرمال‌سازی جست‌وجوی فارسی و ساختار محتوای آفلاین را پوشش می‌دهند.

---

# English

Hamechidan is an offline-first Persian trivia quiz game and Q&A encyclopedia for teenagers aged 12–17, built with Flutter for Android and installable web/PWA. Version 1.0 adds 8 worlds × 4 levels (32 levels, 120 four-option questions), timer, hearts, combo scoring, 1–3 stars, progressive unlocking, persistent progress, an owl mascot, custom launcher icon and splash screens.

The app identity is centrally configured in `config/app_config.json`. Run `python3 tool/sync_app_config.py` after changing the app name, tagline, Android application ID, or web title.

Local setup requires Flutter stable, Dart, and Python 3. See the commands above. The default CI APK uses Flutter's debug signing unless a release keystore is configured through GitHub Actions Secrets.
