import 'dart:io';

import 'package:flutter/material.dart';
import 'package:rafiq_app/core/api/api_error.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/core/utils/helpers/media_picker_helper.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/features/specialist/data/models/models.dart';
import 'package:rafiq_app/features/specialist/presentation/utils/specialist_medical_report_form_helpers.dart';
import 'package:rafiq_app/features/specialist/presentation/utils/specialist_medical_report_form_loader.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/medical_report_details_form_card.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/medical_report_header_card.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/shared/shared.dart';

class SpecialistMedicalReportFormPage extends StatefulWidget {
  const SpecialistMedicalReportFormPage({super.key});

  @override
  State<SpecialistMedicalReportFormPage> createState() =>
      _SpecialistMedicalReportFormPageState();
}

class _SpecialistMedicalReportFormPageState
    extends State<SpecialistMedicalReportFormPage> {
  final SpecialistMedicalReportFormLoader _formLoader =
      const SpecialistMedicalReportFormLoader();
  final TextEditingController _notesController = TextEditingController();

  late Future<List<ChildOption>> _childrenFuture;

  String? _childId;
  File? _selectedFile;
  bool _uploading = false;

  @override
  void initState() {
    super.initState();
    _childrenFuture = _loadInitialChildren();
  }

  Future<List<ChildOption>> _loadInitialChildren() async {
    final children = await _formLoader.loadChildOptions();

    if (mounted && _childId == null && children.isNotEmpty) {
      setState(() {
        _childId = children.first.id;
      });
    }

    return children;
  }

  Future<void> _pickPdfFile() async {
    final file = await MediaPickerHelper.pickPdfFile();
    if (file == null || !mounted) return;

    setState(() {
      _selectedFile = file;
    });
  }

  Future<void> _uploadReport() async {
    final validationMessage = SpecialistMedicalReportFormHelpers.validateUpload(
      childId: _childId,
      selectedFile: _selectedFile,
    );

    if (validationMessage != null) {
      _showSnackBar(validationMessage);
      return;
    }

    setState(() => _uploading = true);

    try {
      await _formLoader.uploadMedicalReport(
        childId: _childId!,
        file: _selectedFile!,
        notes: _notesController.text.trim(),
      );

      if (!mounted) return;

      _showSnackBar('تم رفع التقرير الطبي بنجاح');
      Navigator.of(context).pop(true);
    } on SpecialistMedicalReportFormException catch (error) {
      if (!mounted) return;
      _showSnackBar(error.message);
    } on ApiError catch (error) {
      if (!mounted) return;
      _showSnackBar(error.getDisplayMessage());
    } catch (_) {
      if (!mounted) return;
      _showSnackBar('تعذر رفع التقرير الطبي');
    } finally {
      if (mounted) {
        setState(() => _uploading = false);
      }
    }
  }

  void _selectChild(String? childId) {
    setState(() {
      _childId = childId;
    });
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<ChildOption>>(
      future: _childrenFuture,
      builder: (context, snapshot) {
        final children = snapshot.data ?? const [];
        final hasChildren = children.isNotEmpty;
        final fileName = SpecialistMedicalReportFormHelpers.selectedFileName(
          _selectedFile,
        );

        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          appBar: AppBar(
            title: const Text('رفع تقرير طبي'),
            centerTitle: true,
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const MedicalReportHeaderCard(),
              const SizedBox(height: 14),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                runSpacing: 8,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: context.adaptiveSurface,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      border: Border.all(
                        color: context.adaptiveStroke.withValues(alpha: 0.75),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color:
                                AppColor.primaryColor.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: Text(
                              '1',
                              style: TextStyle(
                                color: AppColor.primaryColor,
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'اختر الطفل',
                          style: TextStyle(
                            color: context.adaptiveTextPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.child_care_rounded,
                            size: 15, color: AppColor.primaryColor),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: context.adaptiveSurface,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      border: Border.all(
                        color: context.adaptiveStroke.withValues(alpha: 0.75),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color:
                                AppColor.primaryColor.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: Text(
                              '2',
                              style: TextStyle(
                                color: AppColor.primaryColor,
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'أرفق PDF',
                          style: TextStyle(
                            color: context.adaptiveTextPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.picture_as_pdf_rounded,
                            size: 15, color: AppColor.primaryColor),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: context.adaptiveSurface,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      border: Border.all(
                        color: context.adaptiveStroke.withValues(alpha: 0.75),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color:
                                AppColor.primaryColor.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: Text(
                              '3',
                              style: TextStyle(
                                color: AppColor.primaryColor,
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'ارفع التقرير',
                          style: TextStyle(
                            color: context.adaptiveTextPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.cloud_upload_rounded,
                            size: 15, color: AppColor.primaryColor),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (snapshot.connectionState == ConnectionState.waiting)
                const SpecialistSurfaceCard(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 18),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                )
              else if (!hasChildren)
                const SpecialistSurfaceCard(
                  child: Text(
                    'لا توجد حالات مسندة لك حاليًا لرفع تقرير طبي.',
                    textAlign: TextAlign.right,
                  ),
                )
              else
                MedicalReportDetailsFormCard(
                  children: children,
                  selectedChildId: _childId,
                  notesController: _notesController,
                  onChildChanged: _selectChild,
                ),
              if (hasChildren) ...[
                const SizedBox(height: 14),
                SpecialistSurfaceCard(
                  border: Border.all(
                    color: (_selectedFile == null
                            ? context.adaptiveStroke
                            : AppColor.primaryColor)
                        .withValues(alpha: 0.24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 54,
                            height: 54,
                            decoration: BoxDecoration(
                              color: _selectedFile == null
                                  ? context.adaptiveInputFill
                                  : const Color(0xFFEAF7F6),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Icon(
                              _selectedFile == null
                                  ? Icons.picture_as_pdf_outlined
                                  : Icons.verified_rounded,
                              color: _selectedFile == null
                                  ? context.adaptiveTextSecondary
                                  : AppColor.primaryColor,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  'ملف التقرير',
                                  textAlign: TextAlign.right,
                                  style: TextStyle(
                                    color: context.adaptiveTextPrimary,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _selectedFile == null
                                      ? 'لم يتم اختيار ملف بعد. الصيغة المدعومة هي PDF فقط.'
                                      : fileName,
                                  textAlign: TextAlign.right,
                                  style: TextStyle(
                                    color: context.adaptiveTextSecondary,
                                    height: 1.6,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: context.adaptiveInputFill,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              _selectedFile == null
                                  ? 'اسحب انتباهك هنا لرفع الملف'
                                  : 'تم تجهيز الملف للرفع',
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                color: context.adaptiveTextPrimary,
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              _selectedFile == null
                                  ? 'اختر التقرير الطبي من جهازك وسيتم ربطه بملف الطفل مباشرة.'
                                  : 'يمكنك تغيير الملف إذا أردت قبل تنفيذ الرفع النهائي.',
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                color: context.adaptiveTextSecondary,
                                height: 1.6,
                              ),
                            ),
                            const SizedBox(height: 14),
                            SpecialistOutlineButton(
                              label: _selectedFile == null
                                  ? 'اختيار ملف PDF'
                                  : 'تغيير الملف',
                              icon: Icons.upload_file_rounded,
                              onPressed: _pickPdfFile,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 14),
              SpecialistSurfaceCard(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF7F6),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.info_outline_rounded,
                        color: AppColor.primaryColor,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'بعد الرفع سيظهر التقرير في قائمة التقارير الطبية ويمكن فتح الملف مباشرة من شاشة التفاصيل.',
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          color: context.adaptiveTextSecondary,
                          height: 1.6,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              SpecialistPrimaryButton(
                label: _uploading ? 'جارٍ الرفع...' : 'رفع التقرير الطبي الآن',
                icon: Icons.cloud_upload_rounded,
                onPressed: () {
                  if (_uploading || !hasChildren) return;
                  _uploadReport();
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
