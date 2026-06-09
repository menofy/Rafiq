// import 'package:flutter/material.dart';
// import 'package:rafiq_app/core/api/api_error.dart';
// import 'package:rafiq_app/core/config/app_config.dart';
// import 'package:rafiq_app/core/constants/app_constants.dart';
// import 'package:rafiq_app/core/di/injection_container.dart';
// import 'package:rafiq_app/core/extensions/theme_extensions.dart';
// import 'package:rafiq_app/core/services/dashboards_service.dart';
// import 'package:rafiq_app/core/theme/app_colors.dart';
// import 'package:rafiq_app/core/theme/app_tokens.dart';
// import 'package:rafiq_app/shared/widgets/shared_widgets.dart';

// class GuardianDashboardPage extends StatefulWidget {
//   const GuardianDashboardPage({
//     super.key,
//     required this.onSelectTab,
//   });

//   final ValueChanged<int> onSelectTab;

//   @override
//   State<GuardianDashboardPage> createState() => _GuardianDashboardPageState();
// }

// class _GuardianDashboardPageState extends State<GuardianDashboardPage> {
//   late Future<_GuardianDashboardData> _future;

//   @override
//   void initState() {
//     super.initState();
//     _future = _loadDashboard();
//   }

//   Future<_GuardianDashboardData> _loadDashboard() async {
//     if (AppConstants.useMockAuth || !AppConfig.isApiConfigured) {
//       return _GuardianDashboardData.fallback();
//     }

//     try {
//       final data = await sl<DashboardsService>().getParentDashboard();
//       return _GuardianDashboardData(
//         parentName: _readString(
//           data,
//           const ['parentName', 'fullName', 'name'],
//           fallback: 'ولي الأمر',
//         ),
//         childrenCount: _readInt(
//           data,
//           const ['childrenCount', 'totalChildren', 'myChildrenCount'],
//           fallback: 1,
//         ),
//         upcomingAppointments: _readInt(
//           data,
//           const [
//             'upcomingAppointments',
//             'appointmentsCount',
//             'nextAppointments'
//           ],
//           fallback: 2,
//         ),
//         reportsCount: _readInt(
//           data,
//           const ['reportsCount', 'medicalReportsCount', 'progressReportsCount'],
//           fallback: 4,
//         ),
//         completedExercises: _readInt(
//           data,
//           const ['completedExercises', 'completedSessions', 'completedTasks'],
//           fallback: 7,
//         ),
//         summary: _readString(
//           data,
//           const ['summary', 'statusSummary', 'headline'],
//           fallback: 'تابع أطفالك، تقاريرهم، والتمارين اليومية من مكان واحد.',
//         ),
//       );
//     } on ApiError {
//       return _GuardianDashboardData.fallback();
//     } catch (_) {
//       return _GuardianDashboardData.fallback();
//     }
//   }

//   int _readInt(
//     Map<String, dynamic> source,
//     List<String> keys, {
//     required int fallback,
//   }) {
//     for (final key in keys) {
//       final value = source[key];
//       if (value is int) return value;
//       if (value is num) return value.toInt();
//       if (value is String) {
//         final parsed = int.tryParse(value);
//         if (parsed != null) return parsed;
//       }
//     }
//     return fallback;
//   }

//   String _readString(
//     Map<String, dynamic> source,
//     List<String> keys, {
//     required String fallback,
//   }) {
//     for (final key in keys) {
//       final value = source[key];
//       if (value is String && value.trim().isNotEmpty) {
//         return value.trim();
//       }
//     }
//     return fallback;
//   }

//   void _refresh() {
//     setState(() {
//       _future = _loadDashboard();
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Directionality(
//       textDirection: TextDirection.rtl,
//       child: Scaffold(
//         backgroundColor: Colors.transparent,
//         body: FutureBuilder<_GuardianDashboardData>(
//           future: _future,
//           builder: (context, snapshot) {
//             if (snapshot.connectionState == ConnectionState.waiting) {
//               return const SafeArea(
//                 child: Padding(
//                   padding: EdgeInsets.all(AppSpacing.md),
//                   child: AppSkeletonList(count: 4),
//                 ),
//               );
//             }

//             final data = snapshot.data ?? _GuardianDashboardData.fallback();

//             return SafeArea(
//               child: ListView(
//                 padding: const EdgeInsets.fromLTRB(
//                   AppSpacing.md,
//                   AppSpacing.md,
//                   AppSpacing.md,
//                   110,
//                 ),
//                 children: [
//                   _DashboardHeroCard(
//                     title: 'لوحة ولي الأمر',
//                     subtitle: 'أهلًا ${data.parentName}',
//                     summary: data.summary,
//                     actionLabel: 'تحديث',
//                     onActionTap: _refresh,
//                   ),
//                   const SizedBox(height: AppSpacing.md),
//                   Row(
//                     children: [
//                       Expanded(
//                         child: _MetricCard(
//                           title: 'الأطفال',
//                           value: '${data.childrenCount}',
//                           icon: Icons.child_care_rounded,
//                           color: AppColor.primaryColor,
//                         ),
//                       ),
//                       const SizedBox(width: AppSpacing.sm),
//                       Expanded(
//                         child: _MetricCard(
//                           title: 'المواعيد',
//                           value: '${data.upcomingAppointments}',
//                           icon: Icons.calendar_month_rounded,
//                           color: const Color(0xFF2E90FA),
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: AppSpacing.sm),
//                   Row(
//                     children: [
//                       Expanded(
//                         child: _MetricCard(
//                           title: 'التقارير',
//                           value: '${data.reportsCount}',
//                           icon: Icons.description_outlined,
//                           color: const Color(0xFFF59E0B),
//                         ),
//                       ),
//                       const SizedBox(width: AppSpacing.sm),
//                       Expanded(
//                         child: _MetricCard(
//                           title: 'التمارين المكتملة',
//                           value: '${data.completedExercises}',
//                           icon: Icons.fitness_center_rounded,
//                           color: const Color(0xFF12B76A),
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: AppSpacing.lg),
//                   _ActionSection(
//                     title: 'اختصارات سريعة',
//                     buttons: [
//                       _DashboardAction(
//                         label: 'أطفالي',
//                         icon: Icons.groups_rounded,
//                         onTap: () => widget.onSelectTab(1),
//                       ),
//                       _DashboardAction(
//                         label: 'مكتبة التمارين',
//                         icon: Icons.menu_book_rounded,
//                         onTap: () => widget.onSelectTab(2),
//                       ),
//                       _DashboardAction(
//                         label: 'إعدادات الحساب',
//                         icon: Icons.manage_accounts_outlined,
//                         onTap: () => widget.onSelectTab(3),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             );
//           },
//         ),
//       ),
//     );
//   }
// }

// class _GuardianDashboardData {
//   const _GuardianDashboardData({
//     required this.parentName,
//     required this.childrenCount,
//     required this.upcomingAppointments,
//     required this.reportsCount,
//     required this.completedExercises,
//     required this.summary,
//   });

//   final String parentName;
//   final int childrenCount;
//   final int upcomingAppointments;
//   final int reportsCount;
//   final int completedExercises;
//   final String summary;

//   factory _GuardianDashboardData.fallback() {
//     return const _GuardianDashboardData(
//       parentName: 'أحمد',
//       childrenCount: 1,
//       upcomingAppointments: 2,
//       reportsCount: 4,
//       completedExercises: 7,
//       summary: 'تابع أطفالك، التقارير الطبية، وخطة التمارين اليومية بسهولة.',
//     );
//   }
// }

// class _DashboardHeroCard extends StatelessWidget {
//   const _DashboardHeroCard({
//     required this.title,
//     required this.subtitle,
//     required this.summary,
//     required this.actionLabel,
//     required this.onActionTap,
//   });

//   final String title;
//   final String subtitle;
//   final String summary;
//   final String actionLabel;
//   final VoidCallback onActionTap;

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.all(AppSpacing.md),
//       decoration: BoxDecoration(
//         gradient: AppGradients.brand,
//         borderRadius: BorderRadius.circular(AppRadius.lg),
//         boxShadow: AppShadows.elevated(context.isDarkMode),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.end,
//         children: [
//           Row(
//             children: [
//               InkWell(
//                 onTap: onActionTap,
//                 borderRadius: BorderRadius.circular(AppRadius.pill),
//                 child: Container(
//                   width: 34,
//                   height: 34,
//                   decoration: BoxDecoration(
//                     color: Colors.white.withValues(alpha: 0.18),
//                     shape: BoxShape.circle,
//                   ),
//                   child: const Icon(
//                     Icons.refresh_rounded,
//                     color: AppColor.white,
//                     size: 18,
//                   ),
//                 ),
//               ),
//               const Spacer(),
//               Text(
//                 title,
//                 style: const TextStyle(
//                   color: AppColor.white,
//                   fontSize: 22,
//                   fontWeight: FontWeight.w700,
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: AppSpacing.lg),
//           Text(
//             subtitle,
//             style: const TextStyle(
//               color: AppColor.white,
//               fontSize: 24,
//               fontWeight: FontWeight.w800,
//             ),
//           ),
//           const SizedBox(height: AppSpacing.xs),
//           Text(
//             summary,
//             style: const TextStyle(
//               color: Colors.white70,
//               fontSize: 13,
//               height: 1.5,
//             ),
//           ),
//           const SizedBox(height: AppSpacing.md),
//           Align(
//             alignment: Alignment.centerLeft,
//             child: Text(
//               actionLabel,
//               style: const TextStyle(
//                 color: Colors.white,
//                 fontWeight: FontWeight.w700,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _MetricCard extends StatelessWidget {
//   const _MetricCard({
//     required this.title,
//     required this.value,
//     required this.icon,
//     required this.color,
//   });

//   final String title;
//   final String value;
//   final IconData icon;
//   final Color color;

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.all(AppSpacing.md),
//       decoration: BoxDecoration(
//         color: context.adaptiveSurface,
//         borderRadius: BorderRadius.circular(AppRadius.lg),
//         boxShadow: AppShadows.card(context.isDarkMode),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.end,
//         children: [
//           CircleAvatar(
//             radius: 18,
//             backgroundColor: color.withValues(alpha: 0.12),
//             child: Icon(icon, color: color, size: 18),
//           ),
//           const SizedBox(height: AppSpacing.md),
//           Text(
//             value,
//             style: TextStyle(
//               color: context.adaptiveTextPrimary,
//               fontSize: 28,
//               fontWeight: FontWeight.w800,
//             ),
//           ),
//           const SizedBox(height: AppSpacing.xxs),
//           Text(
//             title,
//             style: TextStyle(
//               color: context.adaptiveTextSecondary,
//               fontSize: 12,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _ActionSection extends StatelessWidget {
//   const _ActionSection({
//     required this.title,
//     required this.buttons,
//   });

//   final String title;
//   final List<_DashboardAction> buttons;

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.all(AppSpacing.md),
//       decoration: BoxDecoration(
//         color: context.adaptiveSurface,
//         borderRadius: BorderRadius.circular(AppRadius.lg),
//         boxShadow: AppShadows.card(context.isDarkMode),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.end,
//         children: [
//           Text(
//             title,
//             style: TextStyle(
//               color: context.adaptiveTextPrimary,
//               fontSize: 18,
//               fontWeight: FontWeight.w700,
//             ),
//           ),
//           const SizedBox(height: AppSpacing.md),
//           ...buttons.map(
//             (button) => Padding(
//               padding: const EdgeInsets.only(bottom: AppSpacing.sm),
//               child: InkWell(
//                 onTap: button.onTap,
//                 borderRadius: BorderRadius.circular(AppRadius.md),
//                 child: Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: AppSpacing.md,
//                     vertical: 14,
//                   ),
//                   decoration: BoxDecoration(
//                     color: context.adaptiveBackground,
//                     borderRadius: BorderRadius.circular(AppRadius.md),
//                   ),
//                   child: Row(
//                     children: [
//                       Icon(
//                         Icons.chevron_left_rounded,
//                         color: context.adaptiveTextSecondary,
//                       ),
//                       const Spacer(),
//                       Text(
//                         button.label,
//                         style: TextStyle(
//                           color: context.adaptiveTextPrimary,
//                           fontWeight: FontWeight.w700,
//                         ),
//                       ),
//                       const SizedBox(width: AppSpacing.sm),
//                       CircleAvatar(
//                         radius: 18,
//                         backgroundColor: AppColor.primarySoft,
//                         child: Icon(
//                           button.icon,
//                           color: AppColor.primaryColor,
//                           size: 18,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _DashboardAction {
//   const _DashboardAction({
//     required this.label,
//     required this.icon,
//     required this.onTap,
//   });

//   final String label;
//   final IconData icon;
//   final VoidCallback onTap;
// }
