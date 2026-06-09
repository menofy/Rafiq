import 'package:flutter/material.dart';
import 'package:rafiq_app/core/models/child.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/shared/widgets/shared_widgets.dart';
import 'package:rafiq_app/features/guardian/presentation/widgets/guardian_shared_widgets.dart';

class GuardianSelectedChildCard extends StatelessWidget {
  const GuardianSelectedChildCard({
    super.key,
    required this.isLoading,
    required this.children,
    required this.selectedChild,
    required this.onSelectChild,
    required this.onOpenWorkspace,
  });

  final bool isLoading;
  final List<Child> children;
  final Child? selectedChild;
  final ValueChanged<String?> onSelectChild;
  final VoidCallback onOpenWorkspace;

  @override
  Widget build(BuildContext context) {
    return GuardianSurfaceCard(
      padding: const EdgeInsets.all(14),
      child: isLoading
          ? const GuardianLoadingStateWidget()
          : children.isEmpty
              ? const GuardianEmptyStateWidget(
                  title: 'لا توجد بيانات أطفال متصلة حاليًا',
                  subtitle: 'يرجى ربط حسابك بملف طفلك للمتابعة.',
                  icon: Icons.person_off_rounded,
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      children.length > 1
                          ? 'الطفل المحدد حاليًا'
                          : 'طفلك المسجل',
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                    ),
                    if (children.length > 1) ...[
                      const SizedBox(height: 12),
                      GuardianChildSelector(
                        children: children,
                        selectedChildId: selectedChild?.id,
                        onSelected: onSelectChild,
                      ),
                    ],
                    if (selectedChild != null) ...[
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          ChildProfileAvatar(
                            childId: selectedChild!.id,
                            childName: selectedChild!.fullName,
                            size: 56,
                            circular: false,
                            borderRadius: 18,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  selectedChild!.fullName,
                                  textAlign: TextAlign.right,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 18,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  (selectedChild!.diagnosis ?? '')
                                          .trim()
                                          .isNotEmpty
                                      ? selectedChild!.diagnosis!
                                      : 'بانتظار إضافة التشخيص الطبي',
                                  textAlign: TextAlign.right,
                                  style: const TextStyle(
                                    color: AppColor.textSecondary,
                                    height: 1.45,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Align(
                        alignment: Alignment.centerRight,
                        child: OutlinedButton.icon(
                          onPressed: onOpenWorkspace,
                          icon: const Icon(Icons.arrow_outward_rounded),
                          label: const Text('فتح مساحة الطفل'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColor.primaryColor,
                            side: const BorderSide(
                              color: AppColor.primaryColor,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
    );
  }
}
