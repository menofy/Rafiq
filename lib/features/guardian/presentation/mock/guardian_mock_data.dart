import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/features/guardian/data/models/guardian_models_export.dart';

const guardianHomeStats = [
  GuardianStatItem(
    label: 'الرسائل',
    value: '5',
    icon: Icons.chat_bubble_outline_rounded,
    color: Color(0xFFF0A72E),
  ),
  GuardianStatItem(
    label: 'التمارين',
    value: '12',
    icon: Icons.menu_book_rounded,
    color: AppColor.primaryColor,
  ),
  GuardianStatItem(
    label: 'المواعيد',
    value: '3',
    icon: Icons.calendar_today_rounded,
    color: Color(0xFF2E90FA),
  ),
];

const guardianAppointments = [
  GuardianAppointmentItem(
    name: 'د. محمد أحمد',
    subtitle: 'أخصائي علاج طبيعي',
    date: '2024-01-15',
    time: '10:00 ص',
    mode: 'أونلاين',
    modeColor: Color(0xFFE8F8EE),
    accent: AppColor.primaryColor,
    icon: Icons.health_and_safety_outlined,
  ),
  GuardianAppointmentItem(
    name: 'د. فاطمة علي',
    subtitle: 'أخصائي نطق',
    date: '2024-01-16',
    time: '02:30 م',
    mode: 'حضوري',
    modeColor: Color(0xFFE8EFFF),
    accent: Color(0xFF2E90FA),
    icon: Icons.record_voice_over_rounded,
  ),
  GuardianAppointmentItem(
    name: 'د. نورة أحمد',
    subtitle: 'أخصائي تغذية',
    date: '2024-01-20',
    time: '04:00 م',
    mode: 'حضوري',
    modeColor: Color(0xFFE8EFFF),
    accent: AppColor.primaryColor,
    icon: Icons.restaurant_rounded,
  ),
];

const guardianExerciseLibrary = [
  GuardianExerciseItem(
    title: 'تمارين التوازن',
    subtitle: 'تمارين لتحسين التوازن والتحكم الحركي',
    category: 'علاج طبيعي',
    duration: '15 دقيقة',
    icon: Icons.accessibility_new_rounded,
    progress: 0.7,
    actionLabel: 'ابدأ',
    actionColor: AppColor.primaryColor,
    rating: '4.8',
  ),
  GuardianExerciseItem(
    title: 'تمارين النطق الأساسية',
    subtitle: 'تحسين مخارج الحروف الأساسية',
    category: 'تخاطب',
    duration: '10 دقائق',
    icon: Icons.graphic_eq_rounded,
    progress: 0.35,
    actionLabel: 'ابدأ',
    actionColor: AppColor.primaryColor,
    rating: '4.9',
  ),
  GuardianExerciseItem(
    title: 'التكامل الحسي',
    subtitle: 'أنشطة لتحفيز الجهاز الحسي',
    category: 'تكامل حسي',
    duration: '20 دقيقة',
    icon: Icons.back_hand_outlined,
    progress: 0.55,
    actionLabel: 'ابدأ',
    actionColor: AppColor.primaryColor,
    rating: '4.7',
  ),
  GuardianExerciseItem(
    title: 'تقوية عضلات اليد',
    subtitle: 'تقوية القبضة والمهارات الدقيقة',
    category: 'علاج وظيفي',
    duration: '12 دقيقة',
    icon: Icons.fitness_center_rounded,
    progress: 0.25,
    actionLabel: 'ابدأ',
    actionColor: AppColor.primaryColor,
    rating: '4.6',
  ),
  GuardianExerciseItem(
    title: 'تمارين التنفس والاسترخاء',
    subtitle: 'لخفض التوتر وتحسين التحكم',
    category: 'تنفس',
    duration: '9 دقائق',
    icon: Icons.air_rounded,
    progress: 1,
    actionLabel: 'مكتمل',
    actionColor: Color(0xFF12B76A),
    rating: '4.9',
  ),
];

const guardianChats = [
  GuardianChatItem(
    name: 'د. محمد محمد',
    role: 'أخصائي علاج طبيعي',
    preview: 'تم إرسال خطة التمارين الجديدة',
    time: '10:30 ص',
    icon: Icons.health_and_safety_outlined,
    unreadCount: 2,
  ),
  GuardianChatItem(
    name: 'د. فاطمة علي',
    role: 'أخصائي نطق',
    preview: 'الموعد القادم يوم الخميس',
    time: 'أمس',
    icon: Icons.record_voice_over_rounded,
  ),
  GuardianChatItem(
    name: 'عبدالله السالم',
    role: 'أخصائي علاج وظيفي',
    preview: 'ممتاز، استمر على نفس النمط',
    time: 'الإثنين',
    icon: Icons.psychology_alt_outlined,
  ),
];

const guardianNotifications = [
  GuardianNotificationItem(
    title: 'تذكير بموعد غدًا',
    subtitle: 'لديك جلسة مع د. محمد أحمد غدًا الساعة 10:00 صباحًا.',
    time: 'اليوم',
    icon: Icons.calendar_today_rounded,
    accent: AppColor.primaryColor,
  ),
  GuardianNotificationItem(
    title: 'وقت التمارين اليومية',
    subtitle: 'حان الآن وقت تمارين اليوم لمدة 15 دقيقة.',
    time: 'منذ ساعة',
    icon: Icons.monitor_heart_outlined,
    accent: Color(0xFF2E90FA),
  ),
  GuardianNotificationItem(
    title: 'رسالة جديدة',
    subtitle: 'لديك رسالة جديدة من الأخصائية سارة.',
    time: 'منذ 3 ساعات',
    icon: Icons.chat_bubble_outline_rounded,
    accent: Color(0xFF8E6CF4),
  ),
  GuardianNotificationItem(
    title: 'تقرير جديد',
    subtitle: 'تمت إضافة تقرير جديد بعد جلسة العلاج الطبيعي.',
    time: 'أمس',
    icon: Icons.description_outlined,
    accent: Color(0xFFF0A72E),
  ),
];

const guardianReports = [
  GuardianReportItem(
    title: 'تقرير التقييم الأولي',
    type: 'تقييم',
    date: '15 يناير 2024',
    status: 'جديد',
    statusColor: AppColor.primaryColor,
  ),
  GuardianReportItem(
    title: 'المتابعة الأسبوعية',
    type: 'متابعة',
    date: '14 يناير 2024',
    status: 'متابعة',
    statusColor: Color(0xFF12B76A),
  ),
  GuardianReportItem(
    title: 'التقرير الشهري - ديسمبر',
    type: 'تقرير شهري',
    date: '14 يناير 2024',
    status: 'تقرير شهري',
    statusColor: Color(0xFF8E6CF4),
  ),
  GuardianReportItem(
    title: 'خطة العلاج ربع السنوية',
    type: 'خطة علاج',
    date: '20 ديسمبر 2023',
    status: 'خطة علاج',
    statusColor: Color(0xFFF0A72E),
  ),
];

const guardianProgressStats = [
  GuardianProgressStatItem(
    label: 'إجمالي التمارين',
    value: '24',
    icon: Icons.timer_outlined,
    color: Color(0xFF2E90FA),
  ),
  GuardianProgressStatItem(
    label: 'دقائق مكتملة',
    value: '128',
    icon: Icons.monitor_heart_outlined,
    color: AppColor.primaryColor,
  ),
  GuardianProgressStatItem(
    label: 'الإنجازات',
    value: '5',
    icon: Icons.emoji_events_outlined,
    color: Color(0xFF8E6CF4),
  ),
  GuardianProgressStatItem(
    label: 'الجلسات',
    value: '18',
    icon: Icons.calendar_today_rounded,
    color: Color(0xFFF0A72E),
  ),
];

const guardianAchievements = [
  GuardianAchievementItem(
    title: 'نجم التمارين',
    subtitle: 'أتم 14 تمرينًا هذا الأسبوع',
    icon: Icons.star_rounded,
    color: Color(0xFFFFC92A),
  ),
  GuardianAchievementItem(
    title: 'أسبوع متواصل',
    subtitle: 'التزم أسبوعًا كاملًا',
    icon: Icons.local_fire_department_rounded,
    color: Color(0xFFFF7A45),
  ),
  GuardianAchievementItem(
    title: 'البطل',
    subtitle: '100 يوم نشاط متتالي',
    icon: Icons.track_changes_rounded,
    color: Color(0xFF2E90FA),
  ),
  GuardianAchievementItem(
    title: 'المثابر',
    subtitle: 'تقدم رائع في الجلسات',
    icon: Icons.emoji_events_rounded,
    color: Color(0xFFF0A72E),
  ),
];

const guardianPlans = [
  GuardianPlanItem(
    name: 'الخطة الأساسية',
    price: '300 ج.م / شهر',
    features: [
      '3 جلسات شهريًا',
      'تتبع التمارين',
      'التقارير الأساسية',
      'الدردشة مع المختصين'
    ],
  ),
  GuardianPlanItem(
    name: 'الخطة المميزة',
    price: '499 ج.م / شهر',
    features: [
      '8 جلسات شهريًا',
      'تتبع التمارين المتقدم',
      'جميع التقارير',
      'مكالمات فيديو غير محدودة',
      'استشارات إضافية'
    ],
    highlighted: true,
    badge: 'الأكثر شعبية',
  ),
  GuardianPlanItem(
    name: 'خطة العائلة',
    price: '799 ج.م / شهر',
    features: [
      'كل مميزات الخطة المميزة',
      'حتى 3 أطفال',
      'تقارير مفصلة',
      'دعم على مدار الساعة'
    ],
  ),
];

const guardianPayments = [
  GuardianPaymentItem(
    title: 'اشتراك شهري - الخطة الأساسية',
    amount: '300 ج.م',
    date: '25 مارس 2026',
    status: 'مدفوع',
    statusColor: Color(0xFF12B76A),
  ),
  GuardianPaymentItem(
    title: 'اشتراك شهري - الخطة الأساسية',
    amount: '300 ج.م',
    date: '25 ديسمبر 2025',
    status: 'مدفوع',
    statusColor: Color(0xFF12B76A),
  ),
  GuardianPaymentItem(
    title: 'اشتراك شهري - الخطة الأساسية',
    amount: '300 ج.م',
    date: '25 نوفمبر 2025',
    status: 'مدفوع',
    statusColor: Color(0xFF12B76A),
  ),
];

const guardianCalendarDays = [
  GuardianCalendarDay(label: 'سبت', day: '24'),
  GuardianCalendarDay(label: 'أحد', day: '25'),
  GuardianCalendarDay(label: 'اثنين', day: '26'),
  GuardianCalendarDay(label: 'ثلاثاء', day: '27'),
  GuardianCalendarDay(label: 'أربعاء', day: '28'),
  GuardianCalendarDay(label: 'خميس', day: '29'),
];
