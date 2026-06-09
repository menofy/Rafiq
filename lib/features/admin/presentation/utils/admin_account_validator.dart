class AdminAccountValidator {
  static String? validateCurrentPassword(String? value) {
    if ((value ?? '').trim().isEmpty) {
      return 'أدخل كلمة المرور الحالية';
    }
    return null;
  }

  static String? validateNewPassword(String? value) {
    if ((value ?? '').trim().length < 6) {
      return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
    }
    return null;
  }

  static String? validateConfirmPassword(
    String? value,
    String newPassword,
  ) {
    if ((value ?? '').trim() != newPassword.trim()) {
      return 'كلمتا المرور غير متطابقتين';
    }
    return null;
  }
}
