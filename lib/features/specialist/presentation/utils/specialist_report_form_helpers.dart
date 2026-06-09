import 'package:intl/intl.dart';

class SpecialistReportFormHelpers {
  const SpecialistReportFormHelpers._();

  static String formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  static int periodDays({
    required DateTime fromDate,
    required DateTime toDate,
  }) {
    return toDate.difference(fromDate).inDays + 1;
  }

  static String? validateSubmission({
    required String? childId,
    required DateTime? fromDate,
    required DateTime? toDate,
  }) {
    if (childId == null || fromDate == null || toDate == null) {
      return 'يرجى اختيار الطفل وبداية ونهاية الفترة';
    }

    if (toDate.isBefore(fromDate)) {
      return 'تاريخ النهاية يجب أن يكون بعد البداية';
    }

    return null;
  }
}
