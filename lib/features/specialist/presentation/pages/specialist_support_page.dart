import 'package:flutter/material.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/shared/specialist_buttons.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/shared/specialist_cards.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/shared/shared.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';

class SpecialistSupportPage extends StatelessWidget {
  const SpecialistSupportPage({super.key});

  Future<void> _sendEmail() async {
    final uri = Uri.parse('mailto:support@rafiq-app.com');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _openReportDialog(BuildContext context) async {
    await showSpecialistSupportDialog(
      context,
      title: 'الإبلاغ عن مشكلة',
      hint: 'اكتب وصف المشكلة...',
      successMessage: 'تم إرسال المشكلة (تجريبيًا)',
    );
  }

  Future<void> _openSupportRequest(BuildContext context) async {
    await showSpecialistSupportDialog(
      context,
      title: 'طلب دعم',
      hint: 'اكتب طلبك هنا...',
      successMessage: 'تم إرسال الطلب (تجريبيًا)',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('المساعدة والدعم'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SpecialistSurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Text(
                  'الدعم الفني',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                SpecialistSupportTile(
                  title: 'الإبلاغ عن مشكلة',
                  subTitle: 'إرسال وصف للمشكلة التقنية',
                  icon: Icons.bug_report_outlined,
                  onTap: () => _openReportDialog(context),
                ),
                SpecialistSupportTile(
                  title: 'الأسئلة الشائعة',
                  subTitle: 'قريبًا...',
                  icon: Icons.quiz_outlined,
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('قريبًا')),
                    );
                  },
                ),
                SpecialistSupportTile(
                  title: 'التواصل مع الإدارة',
                  subTitle: 'support@rafiq-app.com',
                  icon: Icons.support_agent_outlined,
                  onTap: _sendEmail,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SpecialistSurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Text(
                  'ملاحظات',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(
                  'يمكنك إرسال طلب دعم وسيتم التواصل معك قريبًا.',
                  style: TextStyle(color: context.adaptiveTextSecondary),
                  textAlign: TextAlign.right,
                ),
                const SizedBox(height: 16),
                SpecialistOutlineButton(
                  label: 'إرسال طلب دعم',
                  color: AppColor.primaryColor,
                  icon: Icons.send_rounded,
                  onPressed: () => _openSupportRequest(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SpecialistSupportTile extends StatelessWidget {
  const SpecialistSupportTile({
    super.key,
    required this.title,
    required this.subTitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subTitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          children: [
            Icon(Icons.chevron_left_rounded,
                color: context.adaptiveTextSecondary),
            const Spacer(),
            Expanded(
              flex: 6,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(title,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 3),
                  Text(
                    subTitle,
                    style: TextStyle(
                        fontSize: 12, color: context.adaptiveTextSecondary),
                    textAlign: TextAlign.right,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            CircleAvatar(
              radius: 20,
              backgroundColor: AppColor.primaryColor.withValues(alpha: 0.12),
              child: Icon(icon, color: AppColor.primaryColor),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> showSpecialistSupportDialog(
  BuildContext context, {
  required String title,
  required String hint,
  required String successMessage,
}) async {
  final controller = TextEditingController();

  await showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: Text(title),
      content: TextField(
        controller: controller,
        maxLines: 4,
        decoration: InputDecoration(
          hintText: hint,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('إلغاء'),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(successMessage)),
            );
          },
          child: const Text('إرسال'),
        ),
      ],
    ),
  );
}
