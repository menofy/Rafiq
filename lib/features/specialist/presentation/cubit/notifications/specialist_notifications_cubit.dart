import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq_app/core/api/api_error.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/features/specialist/data/models/models.dart';
import 'package:rafiq_app/features/specialist/domain/repositories/specialist_repository.dart';
import 'specialist_notifications_state.dart';

class SpecialistNotificationsCubit extends Cubit<SpecialistNotificationsState> {
  final SpecialistRepository _specialistRepository;

  SpecialistNotificationsCubit({
    required SpecialistRepository specialistRepository,
  })  : _specialistRepository = specialistRepository,
        super(const SpecialistNotificationsState());

  Future<void> loadNotifications() async {
    try {
      if (isClosed) return;
      emit(state.copyWith(status: SpecialistNotificationsStatus.loading));

      final data = await _specialistRepository.getNotificationsSummary();

      final List<SpecialistNotificationItem> items = [];

      if (!data.isServerConnected) {
        items.add(
          const SpecialistNotificationItem(
            title: 'الخادم غير متصل',
            subtitle: 'ستظهر الإشعارات بعد تفعيل الاتصال بقاعدة البيانات.',
            time: '',
            icon: Icons.cloud_off_rounded,
            color: AppColor.primaryColor,
          ),
        );
      } else {
        items.add(
          SpecialistNotificationItem(
            title: 'المرضى المرتبطون',
            subtitle: 'عدد الأطفال المسجلين تحت إشرافك: ${data.childrenCount}',
            time: '',
            icon: Icons.groups_rounded,
            color: AppColor.primaryColor,
          ),
        );

        items.add(
          SpecialistNotificationItem(
            title: 'الجلسات العلاجية',
            subtitle: 'إجمالي المواعيد المسجلة: ${data.appointmentsCount}',
            time: '',
            icon: Icons.calendar_today_rounded,
            color: const Color(0xFFF0A72E),
          ),
        );

        items.add(
          SpecialistNotificationItem(
            title: 'تقارير التقدم',
            subtitle: 'عدد التقارير العلاجية المنشأة: ${data.reportsCount}',
            time: '',
            icon: Icons.description_outlined,
            color: const Color(0xFF12B76A),
          ),
        );
      }

      if (isClosed) return;
      emit(state.copyWith(
        status: SpecialistNotificationsStatus.loaded,
        notifications: items,
        clearError: true,
      ));
    } on ApiError catch (e) {
      if (isClosed) return;
      emit(state.copyWith(
        status: SpecialistNotificationsStatus.failure,
        errorMessage: e.getDisplayMessage(),
      ));
    } catch (e) {
      if (isClosed) return;
      emit(state.copyWith(
        status: SpecialistNotificationsStatus.failure,
        errorMessage: 'تعذر تحميل الإشعارات: ${e.toString()}',
      ));
    }
  }
}
