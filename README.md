# مدرسة وسيم الذكية | Waseem Smart School

مشروع أولي لتطبيق تعليمي عربي يدعم Android وأجهزة الكمبيوتر المحمولة. الإصدار الحالي هو **هيكل MVP أولي** وليس منتجاً مكتملاً ولا يحتوي بعد على نموذج ذكاء اصطناعي أو كتب المنهاج.

## المنصات المستهدفة

- Android: APK للتثبيت على هواتف الطلاب.
- Windows: تطبيق سطح مكتب قابل للتثبيت على اللابتوب (ملف تشغيل/حزمة Windows بعد البناء).
- macOS وLinux: يمكن بناء نسخة أصلية لكل نظام من النظام نفسه.

> لا يوجد ملف APK أو EXE جاهز في هذه الحزمة؛ يلزم تثبيت Flutter وأدوات البناء ثم تنفيذ أوامر البناء أدناه. لا يمكن بناء Windows EXE من بيئة Linux/macOS؛ يجب تنفيذ بناء Windows على جهاز Windows.

## الصفوف المبدئية

- الصف الثالث
- الصف السادس
- الصف التاسع
- الصف الحادي عشر العلمي

## المتطلبات

1. Flutter SDK مستقر حديث وDart المرفق معه.
2. Android Studio + Android SDK لبناء Android.
3. Windows 10/11 + Visual Studio 2022 (Desktop development with C++) لبناء Windows.
4. Docker Desktop (اختياري) لتشغيل الخادم وقاعدة البيانات محلياً.

## إعداد Flutter لأول مرة

```bash
flutter doctor
```

من مجلد المشروع فعّل منصات سطح المكتب والهاتف. إذا لم تكن مجلدات المنصات موجودة:

```bash
flutter create --platforms=android,windows,macos,linux .
flutter pub get
```

## التشغيل أثناء التطوير

Android بعد توصيل الهاتف وتفعيل USB debugging:

```bash
flutter devices
flutter run -d <device-id>
```

Windows من PowerShell أو CMD على Windows:

```powershell
flutter run -d windows
```

Linux/macOS:

```bash
flutter run -d linux
flutter run -d macos
```

## بناء ملفات التثبيت

Android APK:

```bash
flutter build apk --release
```

المسار المتوقع: `build/app/outputs/flutter-apk/app-release.apk`

Windows:

```powershell
flutter build windows --release
```

المخرجات المتوقعة داخل `build\windows\x64\runner\Release\`. يمكن لاحقاً تغليفها بمثبت MSI أو MSIX.

Linux:

```bash
flutter build linux --release
```

macOS:

```bash
flutter build macos --release
```

## تشغيل الخادم التجريبي

يتطلب Docker Desktop:

```bash
docker compose up --build
```

ثم افتح:

- `http://localhost:8000/health`
- `http://localhost:8000/api/v1/grades`
- `http://localhost:8000/docs`

أو دون Docker:

```bash
cd backend
python -m venv .venv
# Windows: .venv\\Scripts\\activate
# macOS/Linux: source .venv/bin/activate
pip install -r requirements.txt
uvicorn app.main:app --reload
```

## ملاحظات مهمة قبل الاستخدام الحقيقي

- واجهات التطبيق أولية، وبعض الأزرار مثل الصوت والصور معطلة عمداً حتى يتم ربط خدماتها.
- اختيار الصوت حالياً تجريبي؛ يلزم دمج محرك نطق عربي واختبار اللهجة والمصطلحات المدرسية.
- يجب إدخال نسخ الكتب السورية المعتمدة حسب الصف والمادة والسنة، ثم استخراج النصوص وفهرستها قبل تقديم شرح صفحة بصفحة.
- لا توجد حالياً مصادقة إنتاجية أو ربط قاعدة البيانات من API أو مزود AI. لا تستخدم بيانات طلاب حقيقية في هذه النسخة.
- قبل نشر الخدمة للطلاب داخل سوريا، يجب التحقق من أن مزود الاستضافة والذكاء الاصطناعي يسمح صراحةً بالوصول من سوريا، وتجربة الاتصال من شبكات الطلاب. لا تعتمد على تجاوز القيود الجغرافية.
- كلمة مرور قاعدة البيانات في Docker Compose مخصصة للتطوير المحلي فقط ويجب تغييرها قبل أي نشر.

## الهيكل

```text
lib/                 Flutter UI
backend/             FastAPI starter service
database/schema.sql  Initial PostgreSQL schema
docs/                Product and deployment notes
```
