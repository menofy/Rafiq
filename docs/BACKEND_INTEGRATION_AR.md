# توثيق ربط Flutter مع Backend (عربي)

## 1) ملخص ما تم تنفيذه

تمت مراجعة ملفات التحليل المرسلة من فريق الباك اند (API Overview + PRD + Postman Environment) وتم تحويل طبقة الشبكة في المشروع لتكون متوافقة مع العقود الفعلية للـAPI، بحيث يصبح الناقص فقط هو عنوان الخادم (`Base URL`).

النقاط الرئيسية التي تم تنفيذها:

1. تفعيل `Base URL` ديناميكيًا عبر `dart-define` بدل القيم الثابتة.
2. تعطيل نمط الـmock authentication وتفعيل الاتصال الحقيقي بالباك اند.
3. تحديث `ApiClient` ليدعم:
   - Parsing مرن للـresponse.
   - `PATCH` requests.
   - Refresh token flow مكتمل (تحديث access + refresh + expiry).
4. تحديث نماذج المصادقة لتطابق الـbackend contract:
   - `accessTokenExpiresAtUtc`
   - `requiresPasswordChange`
5. توحيد مسارات وخدمات الـAPI حسب المستندات:
   - Auth, Children, Appointments, MedicalReports, Media, Exercises, TreatmentPlans, Sessions.
6. إضافة خدمات كانت ناقصة حسب الـPRD:
   - Admin
   - Dashboards
   - Profile Images
   - Messages
   - Progress Reports
7. تسجيل الخدمات الجديدة داخل الـDI وService Provider.
8. التحقق النهائي: `dart analyze lib` بدون أخطاء.

---

## 2) الملفات التي تم تعديلها/إضافتها

### ملفات تم تعديلها

- `lib/core/config/app_config.dart`
- `lib/core/constants/app_constants.dart`
- `lib/core/constants/endpoint_constants.dart`
- `lib/core/api/api_client.dart`
- `lib/core/services/service_provider.dart`
- `lib/core/di/injection_container.dart`
- `lib/features/auth/data/datasources/auth_remote_datasource.dart`

### ملفات تم إعادة بنائها (Updated Contracts)

- `lib/core/models/auth_response.dart`
- `lib/core/models/domain_models.dart`
- `lib/core/models/extended_models.dart`
- `lib/core/services/auth_service.dart`
- `lib/core/services/children_service.dart`
- `lib/core/services/appointments_service.dart`
- `lib/core/services/media_service.dart`
- `lib/core/services/sessions_service.dart`
- `lib/core/services/treatment_plans_service.dart`
- `lib/core/services/medical_reports_service.dart`
- `lib/core/services/exercises_service.dart`

### ملفات جديدة مضافة

- `lib/core/services/admin_service.dart`
- `lib/core/services/dashboards_service.dart`
- `lib/core/services/profile_images_service.dart`
- `lib/core/services/messages_service.dart`
- `lib/core/services/progress_reports_service.dart`

---

## 3) كيف أصبح الـBase URL يعمل الآن

المشروع يقرأ عنوان الـAPI من:

- `API_BASE_URL` عبر `String.fromEnvironment`

المكان:

- `lib/core/config/app_config.dart`

القيمة الافتراضية الحالية:

- `https://api.example.com/api/v1`

هذا يعني أنك لا تحتاج تعديل الكود عند وصول الرابط الحقيقي، فقط تمرره وقت التشغيل/البيلد.

---

## 4) المطلوب عند وصول الـURL الحقيقي

نفترض أن الباك اند أرسل:

- `https://your-domain.com/api/v1`

### تشغيل التطبيق في وضع التطوير

```powershell
flutter run --dart-define=API_BASE_URL=https://your-domain.com/api/v1
```

### بناء APK (Release)

```powershell
flutter build apk --release --dart-define=API_BASE_URL=https://your-domain.com/api/v1
```

### بناء AppBundle

```powershell
flutter build appbundle --release --dart-define=API_BASE_URL=https://your-domain.com/api/v1
```

---

## 5) Checklist سريعة بعد استلام الـURL

1. تأكد أن الرابط يحتوي `/api/v1` في النهاية.
2. شغل `flutter run` مع `--dart-define=API_BASE_URL=...`.
3. اختبر Login لحساب Parent أو Specialist.
4. اختبر Refresh token بتجربة Session طويلة أو إعادة فتح التطبيق.
5. اختبر مسار upload ثنائي الخطوات:
   - Upload media
   - Attach media (Session/Profile/Report endpoint)
6. لو ظهر خطأ CORS أو SSL أو timeout، يكون غالبًا إعداد باك اند/شبكة وليس من عقود Flutter.

---

## 6) ملاحظات تشغيل مهمة

1. `useMockAuth` أصبح `false`، وبالتالي التطبيق يعتمد على الـbackend الحقيقي.
2. مسارات API أصبحت متوافقة مع المستندات (حساسة لحالة الأحرف مثل `/Auth/...`).
3. الخدمات جاهزة من ناحية العقود، لكن أي شاشة ما زالت تعتمد على mock data تحتاج ربط UI مباشر بالخدمات عند التنفيذ المرحلي.

---

## 7) مثال عملي جاهز

إذا وصلك هذا الرابط:

- `https://api.rafiqapp.com/api/v1`

شغل:

```powershell
flutter run --dart-define=API_BASE_URL=https://api.rafiqapp.com/api/v1
```

وبالتالي لن تحتاج أي تعديل إضافي في الكود الخاص بعنوان الخادم.
