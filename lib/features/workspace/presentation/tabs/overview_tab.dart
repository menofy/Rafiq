import 'package:flutter/material.dart';
import 'package:rafiq_app/core/utils/enums/enums.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/core/models/child.dart';
import 'package:rafiq_app/core/models/appointment.dart';
import 'package:rafiq_app/core/models/session.dart';
import 'package:rafiq_app/core/models/reports/medical_report.dart';
import 'package:rafiq_app/core/models/reports/progress_report.dart';
import 'package:rafiq_app/core/models/treatment/treatment_plan.dart';
import 'package:rafiq_app/core/models/chat/message_item.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/shared/widgets/shared_widgets.dart';
import 'package:rafiq_app/features/workspace/helpers/workspace_formatters.dart';

import 'package:rafiq_app/features/workspace/presentation/widgets/overview_section_heading.dart';

class WorkspaceOverviewTab extends StatelessWidget {
  const WorkspaceOverviewTab({
    super.key,
    required this.child,
    required this.viewerRoleLabel,
    required this.appointments,
    required this.reports,
    required this.plans,
    required this.sessions,
    required this.messages,
    required this.progressReports,
  });

  final Child child;
  final String viewerRoleLabel;
  final List<Appointment> appointments;
  final List<MedicalReport> reports;
  final List<TreatmentPlan> plans;
  final List<Session> sessions;
  final List<MessageItem> messages;
  final List<ProgressReport> progressReports;

  @override
  Widget build(BuildContext context) {
    final activePlans = plans.where((plan) => plan.isActive).toList();
    final analyzedSessions = sessions
        .where(
          (session) =>
              session.status == SessionStatus.analyzed &&
              session.result != null,
        )
        .toList();
    final processingSessions =
        sessions.where((session) => session.status.isProcessing).length;
    final completedAppointments =
        appointments.where((item) => item.status.isCompleted).length;
    final unreadMessages = messages.where((message) => !message.isRead).length;
    final nextAppointment = resolveNextAppointment(appointments);
    final latestProgress = resolveLatestProgress(progressReports);
    final latestAnalyzedSession = resolveLatestAnalyzedSession(sessions);
    final latestActivities = buildActivities(
      appointments: appointments,
      reports: reports,
      sessions: sessions,
      progressReports: progressReports,
    );
    final careSignal = resolveCareSignal(
      activePlansCount: activePlans.length,
      analyzedSessionsCount: analyzedSessions.length,
      progressCount: progressReports.length,
    );
    final spotlightItems = [
      OverviewSpotlightData(
        title: 'المسار العلاجي',
        headline: careSignal.title,
        body: careSignal.description,
        icon: Icons.favorite_rounded,
        accent: careSignal.accent,
      ),
      OverviewSpotlightData(
        title: 'الموعد القادم',
        headline: nextAppointment == null
            ? 'لا يوجد موعد قادم'
            : formatWorkspaceDateTime(nextAppointment.scheduledAtUtc),
        body: nextAppointment == null
            ? 'أضف موعدًا جديدًا حتى يبقى جدول الطفل واضحًا ومحدثًا.'
            : 'الحالة الحالية: ${nextAppointment.status.displayName} لمدة ${nextAppointment.durationMinutes} دقيقة.',
        icon: Icons.event_available_rounded,
        accent: AppColor.primaryColor,
      ),
      OverviewSpotlightData(
        title: 'آخر قياس أداء',
        headline: latestAnalyzedSession == null
            ? 'بانتظار أول تحليل'
            : '${formatAccuracy(latestAnalyzedSession.result!.accuracyScore)} دقة',
        body: latestAnalyzedSession == null
            ? 'عند تحليل أول جلسة، ستظهر هنا قراءة واضحة للأداء والملاحظات الذكية.'
            : buildLatestSessionBody(latestAnalyzedSession),
        icon: Icons.insights_rounded,
        accent: const Color(0xFF0E7490),
      ),
    ];
    final metrics = [
      OverviewMetricData(
        label: 'المواعيد',
        value: appointments.length.toString(),
        caption: '$completedAppointments مكتمل',
        icon: Icons.calendar_month_rounded,
        accent: const Color(0xFF0F7F81),
      ),
      OverviewMetricData(
        label: 'الجلسات المحللة',
        value: analyzedSessions.length.toString(),
        caption: '${sessions.length} إجمالي',
        icon: Icons.play_circle_fill_rounded,
        accent: const Color(0xFF13678A),
      ),
      OverviewMetricData(
        label: 'الخطط النشطة',
        value: activePlans.length.toString(),
        caption: '${plans.length} خطة',
        icon: Icons.route_rounded,
        accent: const Color(0xFF0E9F6E),
      ),
      OverviewMetricData(
        label: 'تقارير التقدم',
        value: progressReports.length.toString(),
        caption: latestProgress == null
            ? 'بانتظار أول تقرير'
            : '${latestProgress.improvementPercentage.toStringAsFixed(0)}% آخر تحسن',
        icon: Icons.trending_up_rounded,
        accent: const Color(0xFF8B5CF6),
      ),
    ];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.xl,
        ),
        children: [
          WorkspaceOverviewHero(
            child: child,
            viewerRoleLabel: viewerRoleLabel,
            diagnosis: child.diagnosis,
            ageLabel: calculateAge(child.dateOfBirth),
            stats: [
              HeroStatData(
                label: 'جلسات محللة',
                value: analyzedSessions.length.toString(),
              ),
              HeroStatData(
                label: 'خطط نشطة',
                value: activePlans.length.toString(),
              ),
              HeroStatData(
                label: 'تنبيهات',
                value: processingSessions.toString(),
              ),
            ],
            extraChips: [
              OverviewPillData(
                label: child.gender.displayName,
                icon: Icons.wc_rounded,
              ),
              OverviewPillData(
                label: calculateAge(child.dateOfBirth),
                icon: Icons.cake_rounded,
              ),
              OverviewPillData(
                label: viewerRoleLabel,
                icon: Icons.verified_user_rounded,
              ),
              OverviewPillData(
                label: unreadMessages == 0
                    ? 'كل الرسائل مقروءة'
                    : '$unreadMessages رسائل غير مقروءة',
                icon: unreadMessages == 0
                    ? Icons.mark_chat_read_rounded
                    : Icons.mark_chat_unread_rounded,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          const OverviewSectionHeading(
            title: 'مؤشرات رئيسية',
            subtitle: 'لقطة سريعة على حالة المتابعة الحالية.',
          ),
          const SizedBox(height: AppSpacing.sm),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: metrics.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.12,
            ),
            itemBuilder: (context, index) {
              return OverviewMetricTile(data: metrics[index]);
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          const OverviewSectionHeading(
            title: 'قراءة سريعة',
            subtitle: 'ما الذي يحتاج انتباهك الآن داخل رحلة الطفل؟',
          ),
          const SizedBox(height: AppSpacing.sm),
          ...spotlightItems.map(OverviewSpotlightCard.new),
          const SizedBox(height: AppSpacing.lg),
          OverviewActivityTimeline(
            activities: latestActivities,
            reportsCount: reports.length,
            messagesCount: messages.length,
          ),
        ],
      ),
    );
  }
}

class OverviewMetricData {
  const OverviewMetricData({
    required this.label,
    required this.value,
    required this.caption,
    required this.icon,
    required this.accent,
  });

  final String label;
  final String value;
  final String caption;
  final IconData icon;
  final Color accent;
}

class OverviewSpotlightData {
  const OverviewSpotlightData({
    required this.title,
    required this.headline,
    required this.body,
    required this.icon,
    required this.accent,
  });

  final String title;
  final String headline;
  final String body;
  final IconData icon;
  final Color accent;
}

class OverviewPillData {
  const OverviewPillData({
    required this.label,
    required this.icon,
  });

  final String label;
  final IconData icon;
}

class HeroStatData {
  const HeroStatData({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;
}

class OverviewActivityData {
  const OverviewActivityData({
    required this.title,
    required this.subtitle,
    required this.when,
    required this.icon,
    required this.accent,
  });

  final String title;
  final String subtitle;
  final DateTime when;
  final IconData icon;
  final Color accent;
}

class OverviewSignal {
  const OverviewSignal({
    required this.title,
    required this.description,
    required this.accent,
  });

  final String title;
  final String description;
  final Color accent;
}

class WorkspaceOverviewHero extends StatelessWidget {
  const WorkspaceOverviewHero({
    required this.child,
    required this.viewerRoleLabel,
    required this.diagnosis,
    required this.ageLabel,
    required this.stats,
    required this.extraChips,
  });

  final Child child;
  final String viewerRoleLabel;
  final String? diagnosis;
  final String ageLabel;
  final List<HeroStatData> stats;
  final List<OverviewPillData> extraChips;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            Color(0xFF14989B),
            Color(0xFF0F7F81),
            Color(0xFF0B5361),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColor.primaryDark.withValues(alpha: 0.24),
            blurRadius: 28,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: -36,
            left: -22,
            child: Container(
              width: 128,
              height: 128,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: -42,
            right: -20,
            child: Container(
              width: 146,
              height: 146,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.07),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                children: [
                  Container(
                    width: 62,
                    height: 62,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.18),
                      ),
                    ),
                    child: const Icon(
                      Icons.child_care_rounded,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.auto_awesome_rounded,
                          color: Colors.white,
                          size: 14,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'نظرة عامة',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.96),
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                child.fullName,
                textAlign: TextAlign.right,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  height: 1.05,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                diagnosis?.trim().isNotEmpty == true
                    ? diagnosis!
                    : 'لم يتم تسجيل تشخيص بعد. أضف بيانات الطفل الطبية لتظهر هنا بشكل أوضح.',
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.84),
                  fontSize: 13,
                  height: 1.55,
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.end,
                children: extraChips
                    .map(
                      (chip) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.12),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(chip.icon, color: Colors.white, size: 14),
                            const SizedBox(width: 6),
                            Text(
                              chip.label,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 18),
              Row(
                children: stats
                    .map(
                      (item) => Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            left: item == stats.last ? 0 : 8,
                          ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.12),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  item.value,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w900,
                                    height: 1,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  item.label,
                                  textAlign: TextAlign.right,
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.78),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 12),
              Text(
                'العمر: $ageLabel • المشاهد الحالي: $viewerRoleLabel',
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.72),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}


class OverviewMetricTile extends StatelessWidget {
  const OverviewMetricTile({
    required this.data,
  });

  final OverviewMetricData data;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.adaptiveSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: context.adaptiveStroke.withValues(alpha: 0.5),
        ),
        boxShadow: AppShadows.card(context.isDarkMode),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: data.accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(data.icon, color: data.accent, size: 22),
              ),
              const Spacer(),
              Text(
                data.value,
                style: TextStyle(
                  color: context.adaptiveTextPrimary,
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  height: 1,
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            data.label,
            textAlign: TextAlign.right,
            style: TextStyle(
              color: context.adaptiveTextPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            data.caption,
            textAlign: TextAlign.right,
            style: TextStyle(
              color: context.adaptiveTextSecondary.withValues(alpha: 0.78),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class OverviewSpotlightCard extends StatelessWidget {
  const OverviewSpotlightCard(this.data);

  final OverviewSpotlightData data;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: context.adaptiveSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: context.adaptiveStroke.withValues(alpha: 0.45),
        ),
        boxShadow: AppShadows.card(context.isDarkMode),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  data.title,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color: context.adaptiveTextSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  data.headline,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color: context.adaptiveTextPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  data.body,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color:
                        context.adaptiveTextSecondary.withValues(alpha: 0.84),
                    fontSize: 12,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: data.accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(data.icon, color: data.accent, size: 24),
          ),
        ],
      ),
    );
  }
}

class OverviewActivityTimeline extends StatelessWidget {
  const OverviewActivityTimeline({
    required this.activities,
    required this.reportsCount,
    required this.messagesCount,
  });

  final List<OverviewActivityData> activities;
  final int reportsCount;
  final int messagesCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: context.adaptiveSurface,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: context.adaptiveStroke.withValues(alpha: 0.45),
        ),
        boxShadow: AppShadows.card(context.isDarkMode),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColor.primarySoft,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Text(
                  '$reportsCount تقارير • $messagesCount رسائل',
                  style: const TextStyle(
                    color: AppColor.primaryColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                'آخر النشاط',
                style: TextStyle(
                  color: context.adaptiveTextPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'ملخص زمني يساعدك تعرف آخر ما حدث داخل رحلة الطفل.',
            textAlign: TextAlign.right,
            style: TextStyle(
              color: context.adaptiveTextSecondary.withValues(alpha: 0.78),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 14),
          if (activities.isEmpty)
            AppEmptyState(
              title: 'لا يوجد نشاط بعد',
              subtitle:
                  'ابدأ بإضافة موعد أو جلسة أو تقرير حتى تظهر الحركة هنا.',
            )
          else
            ...activities.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;

              return Padding(
                padding: EdgeInsets.only(
                  bottom: index == activities.length - 1 ? 0 : 12,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.only(
                          right: 12,
                          bottom: 8,
                        ),
                        decoration: BoxDecoration(
                          border: Border(
                            right: BorderSide(
                              color: index == activities.length - 1
                                  ? Colors.transparent
                                  : context.adaptiveStroke
                                      .withValues(alpha: 0.55),
                              width: 1.2,
                            ),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              item.title,
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                color: context.adaptiveTextPrimary,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.subtitle,
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                color: context.adaptiveTextSecondary
                                    .withValues(alpha: 0.8),
                                fontSize: 12,
                                height: 1.55,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              formatWorkspaceDateTime(item.when),
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                color: context.adaptiveTextSecondary
                                    .withValues(alpha: 0.65),
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: item.accent.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        item.icon,
                        color: item.accent,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}

Appointment? resolveNextAppointment(List<Appointment> appointments) {
  final now = DateTime.now();
  final upcoming = appointments
      .where(
        (item) =>
            item.status.isActive &&
            item.scheduledAtUtc.toLocal().isAfter(now.subtract(
                  const Duration(minutes: 1),
                )),
      )
      .toList()
    ..sort((a, b) => a.scheduledAtUtc.compareTo(b.scheduledAtUtc));

  if (upcoming.isNotEmpty) {
    return upcoming.first;
  }

  if (appointments.isEmpty) {
    return null;
  }

  final sorted = [...appointments]
    ..sort((a, b) => b.scheduledAtUtc.compareTo(a.scheduledAtUtc));
  return sorted.first;
}

ProgressReport? resolveLatestProgress(List<ProgressReport> items) {
  if (items.isEmpty) return null;
  final sorted = [...items]
    ..sort((a, b) => b.createdAtUtc.compareTo(a.createdAtUtc));
  return sorted.first;
}

Session? resolveLatestAnalyzedSession(List<Session> items) {
  final analyzed = items
      .where((item) =>
          item.status == SessionStatus.analyzed && item.result != null)
      .toList()
    ..sort((a, b) => b.createdAtUtc.compareTo(a.createdAtUtc));
  if (analyzed.isEmpty) {
    return null;
  }
  return analyzed.first;
}

List<OverviewActivityData> buildActivities({
  required List<Appointment> appointments,
  required List<MedicalReport> reports,
  required List<Session> sessions,
  required List<ProgressReport> progressReports,
}) {
  final items = <OverviewActivityData>[
    ...appointments.map(
      (item) => OverviewActivityData(
        title: 'موعد ${item.status.displayName}',
        subtitle: 'مدة الجلسة ${item.durationMinutes} دقيقة.',
        when: item.scheduledAtUtc,
        icon: Icons.calendar_today_rounded,
        accent: const Color(0xFF0F7F81),
      ),
    ),
    ...reports.map(
      (item) => OverviewActivityData(
        title: 'تم رفع تقرير طبي',
        subtitle: item.notes?.trim().isNotEmpty == true
            ? truncateText(item.notes!, 84)
            : 'تمت إضافة تقرير طبي جديد لملف الطفل.',
        when: item.createdAtUtc,
        icon: Icons.description_rounded,
        accent: const Color(0xFF7C3AED),
      ),
    ),
    ...sessions.map(
      (item) => OverviewActivityData(
        title: 'جلسة ${item.status.displayName}',
        subtitle: item.result != null
            ? 'الدقة ${formatAccuracy(item.result!.accuracyScore)} مع ${item.result!.mistakeCount} أخطاء.'
            : 'تم تسجيل جلسة جديدة بانتظار الرفع أو التحليل.',
        when: item.createdAtUtc,
        icon: Icons.videocam_rounded,
        accent: const Color(0xFF13678A),
      ),
    ),
    ...progressReports.map(
      (item) => OverviewActivityData(
        title: 'تقرير تقدم جديد',
        subtitle:
            'تحسن ${item.improvementPercentage.toStringAsFixed(0)}% خلال ${item.sessionFrequency} جلسات.',
        when: item.createdAtUtc,
        icon: Icons.insights_rounded,
        accent: const Color(0xFF8B5CF6),
      ),
    ),
  ]..sort((a, b) => b.when.compareTo(a.when));

  return items.take(4).toList();
}

OverviewSignal resolveCareSignal({
  required int activePlansCount,
  required int analyzedSessionsCount,
  required int progressCount,
}) {
  if (activePlansCount == 0) {
    return const OverviewSignal(
      title: 'الخطة العلاجية غير مفعلة بعد',
      description:
          'ابدأ بخطة علاج نشطة حتى تتحول مساحة الطفل من عرض بيانات إلى رحلة متابعة متكاملة.',
      accent: Color(0xFFF59E0B),
    );
  }

  if (analyzedSessionsCount == 0) {
    return const OverviewSignal(
      title: 'الخطة بدأت لكن التحليل لم يصل بعد',
      description:
          'يوجد مسار علاجي نشط، لكننا ما زلنا ننتظر أول جلسة محللة لقياس الأداء بشكل واضح.',
      accent: Color(0xFF0E7490),
    );
  }

  if (progressCount == 0) {
    return const OverviewSignal(
      title: 'البيانات جاهزة لأول تقرير تقدم',
      description:
          'هناك جلسات محللة بالفعل. هذه لحظة مناسبة لتوليد تقرير تقدم يعكس التطور خلال الفترة.',
      accent: Color(0xFF7C3AED),
    );
  }

  return const OverviewSignal(
    title: 'المتابعة ماشية بشكل قوي',
    description:
        'المسار يحتوي على خطة نشطة وجلسات محللة وتقارير تقدم، وده يدي صورة علاجية أوضح وأغنى.',
    accent: Color(0xFF0E9F6E),
  );
}

String buildLatestSessionBody(Session session) {
  final result = session.result;
  if (result == null) {
    return 'لا توجد نتيجة تحليل مرتبطة بهذه الجلسة بعد.';
  }

  final feedback = result.feedback.trim();
  if (feedback.isEmpty) {
    return 'تم تنفيذ ${result.repetitionCount} تكرارات مع ${result.mistakeCount} أخطاء مسجلة.';
  }

  return truncateText(feedback, 120);
}

String calculateAge(String? dateOfBirth) {
  if (dateOfBirth == null || dateOfBirth.trim().isEmpty) {
    return 'غير محدد';
  }

  try {
    final date = DateTime.parse(dateOfBirth);
    final now = DateTime.now();
    var age = now.year - date.year;
    if (now.month < date.month ||
        (now.month == date.month && now.day < date.day)) {
      age -= 1;
    }
    if (age < 1) {
      return 'أقل من سنة';
    }
    return '$age سنوات';
  } catch (_) {
    return dateOfBirth;
  }
}

String formatAccuracy(double rawAccuracy) {
  final accuracy = rawAccuracy <= 1 ? rawAccuracy * 100 : rawAccuracy;
  return '${accuracy.toStringAsFixed(0)}%';
}

String truncateText(String text, int maxLength) {
  final clean = text.trim().replaceAll(RegExp(r'\s+'), ' ');
  if (clean.length <= maxLength) {
    return clean;
  }
  return '${clean.substring(0, maxLength - 1)}…';
}
