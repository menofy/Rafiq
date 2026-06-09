import 'package:rafiq_app/core/utils/enums/enums.dart';

class ExerciseSessionHelper {
  static String getStatusName(SessionStatus status) {
    switch (status) {
      case SessionStatus.created:
        return 'created (1) - تم إنشاء الجلسة';
      case SessionStatus.submitted:
        return 'submitted (2) - تم إرسال الفيديو';
      case SessionStatus.processing:
        return 'processing (3) - جاري المعالجة';
      case SessionStatus.analyzed:
        return 'analyzed (4) - اكتمل التحليل';
      case SessionStatus.failed:
        return 'failed (5) - فشل التحليل';
    }
  }
}
