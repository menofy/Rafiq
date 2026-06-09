import 'package:flutter/material.dart';
import 'package:rafiq_app/core/models/child.dart';
import 'package:rafiq_app/core/models/appointment.dart';
import 'package:rafiq_app/features/guardian/presentation/widgets/guardian_shared_widgets.dart';
import 'package:rafiq_app/features/guardian/presentation/mappers/appointment_item_mapper.dart';
import 'package:rafiq_app/features/guardian/data/helpers/guardian_scope_resolver.dart';

class GuardianHomeAppointmentsSection extends StatelessWidget {
  const GuardianHomeAppointmentsSection({
    super.key,
    required this.children,
    required this.appointments,
    required this.directory,
    required this.selectedChildId,
    required this.backendConnected,
  });

  final List<Child> children;
  final List<Appointment> appointments;
  final GuardianSpecialistDirectory directory;
  final String? selectedChildId;
  final bool backendConnected;

  Child? _findChildById(List<Child> children, String childId) {
    for (final child in children) {
      if (child.id == childId) {
        return child;
      }
    }
    return null;
  }

  Widget _buildWaitingCard(String title, String subtitle) {
    return GuardianSurfaceCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.grey,
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Child? getSelectedChild(String? id) {
      final selectedId = id?.trim();
      if (selectedId != null && selectedId.isNotEmpty) {
        return _findChildById(children, selectedId) ??
            (children.isEmpty ? null : children.first);
      }
      return children.isEmpty ? null : children.first;
    }

    final selectedChild = getSelectedChild(selectedChildId);
    final selectedAppointments = selectedChild == null
        ? appointments
        : appointments
            .where((appointment) => appointment.childId == selectedChild.id)
            .toList(growable: false);

    if (!backendConnected) {
      return _buildWaitingCard(
        'لا توجد مواعيد متصلة حاليًا',
        'سيتم عرض الجلسات القادمة فور عودة الاتصال بالخادم.',
      );
    }

    if (selectedAppointments.isEmpty) {
      return _buildWaitingCard(
        selectedChild == null
            ? 'لا توجد جلسات قادمة'
            : 'لا توجد جلسات قادمة لـ ${selectedChild.fullName}',
        selectedChild == null
            ? 'عند قيام الأخصائي بحجز جلسة جديدة ستظهر هنا مباشرة.'
            : 'عند إضافة جلسة جديدة للطفل المحدد ستظهر هنا مباشرة.',
      );
    }

    return Column(
      children: selectedAppointments.take(3).map((item) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: GuardianCompactAppointmentCard(
            item: AppointmentItemMapper.map(item, children, directory),
          ),
        );
      }).toList(growable: false),
    );
  }
}
