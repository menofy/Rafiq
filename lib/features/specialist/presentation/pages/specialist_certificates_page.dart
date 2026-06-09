import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/specialist_certificates_widgets.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/specialist_shared_widgets.dart';

class SpecialistCertificatesPage extends StatefulWidget {
  const SpecialistCertificatesPage({super.key});

  @override
  State<SpecialistCertificatesPage> createState() =>
      _SpecialistCertificatesPageState();
}

class _SpecialistCertificatesPageState
    extends State<SpecialistCertificatesPage> {
  final List<SpecialistCertificateItem> _items = [
    const SpecialistCertificateItem(
      title: 'شهادة مزاولة العلاج',
      subTitle: 'تم اعتمادها داخل النظام',
      icon: Icons.verified_outlined,
    ),
    const SpecialistCertificateItem(
      title: 'رخصة مزاولة مهنة',
      subTitle: 'سارية ضمن الملف المهني',
      icon: Icons.workspace_premium_outlined,
    ),
  ];

  bool _uploading = false;

  Future<String?> _showDocumentNameDialog(String defaultName) async {
    final titleController = TextEditingController(text: defaultName);

    if (!mounted) return null;

    return showDialog<String>(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text('اسم المستند'),
          content: TextField(
            controller: titleController,
            decoration: const InputDecoration(
              hintText: 'أدخل اسم الشهادة',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () =>
                  Navigator.pop(context, titleController.text.trim()),
              child: const Text('حفظ'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _pickCertificate() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    );

    if (result == null || result.files.single.path == null) return;

    final path = result.files.single.path!;
    final fileName = result.files.single.name;
    final title = await _showDocumentNameDialog(fileName.split('.').first);

    if (title == null || title.isEmpty) return;

    setState(() => _uploading = true);
    await Future.delayed(const Duration(milliseconds: 700));

    final extension = path.split('.').last.toLowerCase();
    final icon = extension == 'pdf'
        ? Icons.picture_as_pdf_outlined
        : Icons.image_outlined;

    setState(() {
      _items.insert(
        0,
        SpecialistCertificateItem(
          title: title,
          subTitle: 'تم رفع ملف .$extension بنجاح',
          icon: icon,
          localPath: path,
        ),
      );
      _uploading = false;
    });

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تمت إضافة المستند بنجاح')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الشهادات والتراخيص'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SpecialistCertificateSummaryCard(documentCount: _items.length),
          const SizedBox(height: 16),
          SpecialistSurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Text(
                  'الاعتمادات المهنية',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 14),
                ..._items.map(
                  (item) => SpecialistCertificateTile(item: item),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SpecialistCertificateUploadSection(
            uploading: _uploading,
            onUpload: _pickCertificate,
          ),
        ],
      ),
    );
  }
}
