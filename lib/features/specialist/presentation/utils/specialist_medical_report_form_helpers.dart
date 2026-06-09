import 'dart:io';

class SpecialistMedicalReportFormHelpers {
  const SpecialistMedicalReportFormHelpers._();

  static String selectedFileName(File? file) {
    if (file == null) {
      return 'لم يتم اختيار ملف بعد';
    }

    return file.path.split(Platform.pathSeparator).last;
  }

  static String? validateUpload({
    required String? childId,
    required File? selectedFile,
  }) {
    if (childId == null || childId.trim().isEmpty) {
      return 'يرجى اختيار الطفل أولاً';
    }

    if (selectedFile == null) {
      return 'يرجى اختيار ملف PDF للتقرير';
    }

    return null;
  }
}
