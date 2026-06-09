/// Child gender enum
enum ChildGender {
  male(1, 'ذكر'),
  female(2, 'أنثى'),
  other(3, 'آخر');

  final int value;
  final String displayName;

  const ChildGender(this.value, this.displayName);

  /// Convert int value to ChildGender
  static ChildGender? fromValue(int value) {
    return ChildGender.values.firstWhereOrNull((e) => e.value == value);
  }

  /// Convert string to ChildGender
  static ChildGender? fromString(String value) {
    return ChildGender.values.firstWhereOrNull(
      (e) => e.name.toLowerCase() == value.toLowerCase(),
    );
  }
}

/// Appointment status enum
enum AppointmentStatus {
  scheduled(1, 'مجدول'),
  rescheduled(2, 'معاد جدولته'),
  cancelled(3, 'ملغي'),
  completed(4, 'مكتمل'),
  missed(5, 'فائت');

  final int value;
  final String displayName;

  const AppointmentStatus(this.value, this.displayName);

  /// Convert int value to AppointmentStatus
  static AppointmentStatus? fromValue(int value) {
    return AppointmentStatus.values.firstWhereOrNull((e) => e.value == value);
  }

  /// Convert string to AppointmentStatus
  static AppointmentStatus? fromString(String value) {
    return AppointmentStatus.values.firstWhereOrNull(
      (e) => e.name.toLowerCase() == value.toLowerCase(),
    );
  }

  /// Check if appointment is active (can be rescheduled or cancelled)
  bool get isActive => this == scheduled || this == rescheduled;

  /// Check if appointment is completed
  bool get isCompleted => this == completed;

  /// Check if appointment is cancelled
  bool get isCancelled => this == cancelled;
}

/// Media category enum
enum MediaCategory {
  exerciseDemo(1, 'عرض تمرين'),
  profileImage(2, 'صورة الملف الشخصي'),
  reportFile(3, 'ملف التقرير'),
  sessionVideo(4, 'فيديو الجلسة');

  final int value;
  final String displayName;

  const MediaCategory(this.value, this.displayName);

  /// Convert int value to MediaCategory
  static MediaCategory? fromValue(int value) {
    return MediaCategory.values.firstWhereOrNull((e) => e.value == value);
  }

  /// Convert string to MediaCategory
  static MediaCategory? fromString(String value) {
    return MediaCategory.values.firstWhereOrNull(
      (e) => e.name.toLowerCase() == value.toLowerCase(),
    );
  }
}

/// Session status enum
enum SessionStatus {
  created(1, 'تم الإنشاء'),
  submitted(2, 'تم الإرسال'),
  processing(3, 'قيد المعالجة'),
  analyzed(4, 'تم التحليل'),
  failed(5, 'فشل');

  final int value;
  final String displayName;

  const SessionStatus(this.value, this.displayName);

  /// Convert int value to SessionStatus
  static SessionStatus? fromValue(int value) {
    return SessionStatus.values.firstWhereOrNull((e) => e.value == value);
  }

  /// Convert string to SessionStatus
  static SessionStatus? fromString(String value) {
    return SessionStatus.values.firstWhereOrNull(
      (e) => e.name.toLowerCase() == value.toLowerCase(),
    );
  }

  /// Check if session is still processing
  bool get isProcessing =>
      this == created || this == submitted || this == processing;

  /// Check if session is completed
  bool get isCompleted => this == analyzed || this == failed;
}

/// User role enum for authorization
enum UserRole {
  admin('Admin', 'مسؤول'),
  parent('Parent', 'ولي أمر'),
  specialist('Specialist', 'أخصائي');

  final String value;
  final String displayName;

  const UserRole(this.value, this.displayName);

  /// Convert string to UserRole
  static UserRole? fromString(String value) {
    return UserRole.values.firstWhereOrNull(
      (e) => e.value.toLowerCase() == value.toLowerCase(),
    );
  }
}

/// File upload limit enum
enum FileUploadLimit {
  video(
    maxSizeInMb: 100,
    allowedMimes: [
      'video/mp4',
      'video/quicktime',
      'video/x-msvideo',
      'video/webm'
    ],
  ),
  profileImage(
    maxSizeInMb: 5,
    allowedMimes: ['image/jpeg', 'image/png', 'image/webp'],
  ),
  reportFile(
    maxSizeInMb: 200,
    allowedMimes: ['application/pdf'],
  );

  final int maxSizeInMb;
  final List<String> allowedMimes;

  const FileUploadLimit({
    required this.maxSizeInMb,
    required this.allowedMimes,
  });

  /// Get maximum size in bytes
  int get maxSizeInBytes => maxSizeInMb * 1024 * 1024;

  /// Check if MIME type is allowed
  bool isAllowedMimeType(String mimeType) {
    return allowedMimes.contains(mimeType);
  }
}

extension on Iterable<Enum> {
  T? firstWhereOrNull<T extends Enum>(bool Function(T) test) {
    for (final element in this) {
      if (test(element as T)) {
        return element;
      }
    }
    return null;
  }
}
