import 'package:flutter/material.dart';
import 'package:rafiq_app/core/di/injection_container.dart';
import 'package:rafiq_app/core/services/children_service.dart';
import 'package:rafiq_app/features/guardian/presentation/pages/guardian_shell_page.dart';
import 'package:rafiq_app/core/constants/app_constants.dart';
import 'package:rafiq_app/core/services/app_shared_preferences.dart';

class ChildRegistrationPage extends StatefulWidget {
  const ChildRegistrationPage({super.key});

  @override
  State<ChildRegistrationPage> createState() => _ChildRegistrationPageState();
}

class _ChildRegistrationPageState extends State<ChildRegistrationPage> {
  final _nameController = TextEditingController();
  final _diagnosisController = TextEditingController();
  final _birthDateController = TextEditingController();

  int _genderValue = 0;
  bool _isLoading = false;

  Future<void> _submit() async {
    if (_nameController.text.trim().isEmpty ||
        _birthDateController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('من فضلك أكمل بيانات الطفل')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final createdChild = await sl<ChildrenService>().createChild(
        fullName: _nameController.text.trim(),
        dateOfBirth: _birthDateController.text.trim(),
        genderValue: _genderValue,
        diagnosis: _diagnosisController.text.trim(),
      );

      await AppPreferences().setData(
        AppConstants.parentProfileIdKey,
        createdChild.parentProfileId.toString(),
      );

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const GuardianShellPage()),
        (route) => false,
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('فشل إضافة الطفل: $e')),
      );
    }

    setState(() => _isLoading = false);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(2010),
      lastDate: DateTime.now(),
      initialDate: DateTime(2020),
    );

    if (picked != null) {
      _birthDateController.text =
          "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('بيانات الطفل'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'اسم الطفل'),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _birthDateController,
              readOnly: true,
              onTap: _pickDate,
              decoration: const InputDecoration(labelText: 'تاريخ الميلاد'),
            ),
            const SizedBox(height: 15),
            DropdownButtonFormField<int>(
              initialValue: _genderValue,
              decoration: const InputDecoration(labelText: 'النوع'),
              items: const [
                DropdownMenuItem(value: 0, child: Text('ذكر')),
                DropdownMenuItem(value: 1, child: Text('أنثى')),
              ],
              onChanged: (v) {
                setState(() => _genderValue = v ?? 0);
              },
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _diagnosisController,
              decoration: const InputDecoration(labelText: 'الحالة / التشخيص'),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                child: _isLoading
                    ? const CircularProgressIndicator()
                    : const Text('حفظ بيانات الطفل'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
