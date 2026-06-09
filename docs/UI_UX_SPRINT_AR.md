# توثيق Sprint UI/UX (عربي)

## الهدف
تنفيذ أساس قوي قابل للتوسعة بدل تحسينات شكلية فقط، بحيث الواجهة تكون جاهزة للربط الحي مع الـBackend بدون إعادة بناء التصميم من الصفر.

## ما تم تنفيذه فعليًا

### 1) Design System + Tokens
تم إنشاء طبقة tokens موحدة تشمل:
- `spacing`
- `radius`
- `gradient`
- `shadow`
- `motion durations/curves`

الملف:
- `lib/core/theme/app_tokens.dart`

### 2) Semantic Colors كـ Theme Extension
تم إضافة ألوان دلالية للمنتج (success / warning / info / error / offline + surfaces) للـLight/Dark مع دعم interpolation.

الملف:
- `lib/core/theme/app_theme_extensions.dart`

### 3) App Theme Refactor
تم إعادة ضبط الثيم ليصبح أقوى وأكثر ثباتًا:
- تحسين `ColorScheme`
- تحسين `TextTheme`
- تحسين شكل الأزرار/المدخلات
- إضافة transitions موحدة على مستوى التطبيق
- احترام `Reduce Motion`

الملف:
- `lib/core/theme/app_theme.dart`

### 4) Router Transitions موحدة
تم تحويل الانتقالات إلى Fade + Slide مع احترام `Reduce Motion` في حالة الـAccessibility.

الملف:
- `lib/core/routing/app_router.dart`

### 5) Accessibility Helpers
تم إضافة امتدادات جاهزة:
- قراءة `semanticColors` من الثيم
- اكتشاف `reduceMotion`
- helper لتحويل مدة الحركة إلى `Duration.zero` عند الحاجة

الملف:
- `lib/core/extensions/theme_extensions.dart`

### 6) App States جاهزة للاستخدام
تم إنشاء Widgets عامة لحالات المنتج:
- `AppEmptyState`
- `AppErrorState`
- `AppOfflineBanner`
- `AppSkeletonBlock`
- `AppSkeletonCard`
- `AppSkeletonList`

الملف:
- `lib/core/widgets/app_state_widgets.dart`

### 7) Shell Visual Layer + Smart Onboarding
تم إضافة:
- خلفية Shell ديناميكية قابلة لإعادة الاستخدام
- BottomSheet جولة سريعة (3 خطوات) حسب الدور

الملف:
- `lib/core/widgets/app_shell_widgets.dart`

### 8) Guardian/Specialist Shell Upgrade
تم تطبيق:
- App shell background الجديد
- تحريك خفيف عند تغيير التاب
- الاحتفاظ بالصفحات في الذاكرة (IndexedStack)
- Onboarding tour يظهر مرة واحدة لكل دور

الملفات:
- `lib/features/guardian/presentation/pages/guardian_shell_page.dart`
- `lib/features/specialist/presentation/pages/specialist_shell_page.dart`

### 9) Home Tabs Upgrade (Guardian + Specialist)
تم تطبيق:
- Skeleton loading أول مرة
- Pull-to-refresh flow
- Empty/Error/Offline ready states
- Stagger reveal animations للسيكشنز
- Cards وsection surfaces محسّنة

الملفات:
- `lib/features/guardian/presentation/pages/guardian_home_tab.dart`
- `lib/features/specialist/presentation/pages/specialist_home_tab.dart`

### 10) Bottom Navigation Polish
تم تحسين الـBottom Nav (النسختين):
- blur glass effect
- animated selected state
- haptic feedback
- tokenized radii/shadows

الملفات:
- `lib/features/guardian/presentation/widgets/guardian_base_widgets.dart`
- `lib/features/specialist/presentation/widgets/specialist_shared_widgets.dart`

## Verification
تم تشغيل:
- `dart analyze lib`

النتيجة:
- No issues found.

## عند وصول الـURL من الباك إند: أعمل إيه؟

أنت **لا تحتاج تعديل كود**. المشروع جاهز يقرأ الـURL عبر `dart-define`.

المصدر:
- `lib/core/config/app_config.dart`

### تشغيل مباشر بالـURL الحقيقي
```powershell
flutter run --dart-define=API_BASE_URL=https://YOUR-DOMAIN/api/v1
```

### Release APK
```powershell
flutter build apk --release --dart-define=API_BASE_URL=https://YOUR-DOMAIN/api/v1
```

### AppBundle
```powershell
flutter build appbundle --release --dart-define=API_BASE_URL=https://YOUR-DOMAIN/api/v1
```

## ملاحظات مهمة
- لازم الـURL يكون بصيغة صحيحة وغالبًا ينتهي بـ`/api/v1` حسب بيئة الباك إند.
- أي Timeout/SSL/CORS بعد وضع الـURL غالبًا يكون إعدادات شبكة/خادم.
- ملف التوثيق الخاص بربط الباك إند موجود أيضًا:
  - `docs/BACKEND_INTEGRATION_AR.md`

## الخطوة التالية المقترحة (Sprint 2)
1. ربط Home Tabs ببيانات حقيقية بدل mock تدريجيًا.
2. تطبيق نفس state/motion system على شاشات appointments/chats/reports.
3. إضافة `component playground` بسيط داخلي لاختبار الـwidgets بصريًا.
4. إعداد visual regression snapshots لأهم الشاشات.
