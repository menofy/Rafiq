import 'package:flutter/material.dart';
import 'package:rafiq_app/core/api/api_error.dart';
import 'package:rafiq_app/features/specialist/data/models/models.dart';
import 'package:rafiq_app/features/specialist/presentation/utils/specialist_report_form_helpers.dart';
import 'package:rafiq_app/features/specialist/presentation/utils/specialist_report_form_loader.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/specialist_report_form_widgets.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/shared/shared.dart';

class SpecialistReportFormPage extends StatefulWidget {
  const SpecialistReportFormPage({super.key});

  @override
  State<SpecialistReportFormPage> createState() =>
      _SpecialistReportFormPageState();
}

class _SpecialistReportFormPageState extends State<SpecialistReportFormPage> {
  final SpecialistReportFormLoader _formLoader =
      SpecialistReportFormLoader.fromServiceLocator();

  late Future<List<ChildOption>> _childrenFuture;

  String? _selectedChildId;
  DateTime? _fromDate;
  DateTime? _toDate;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _childrenFuture = _loadInitialChildren();
  }

  Future<List<ChildOption>> _loadInitialChildren() async {
    final children = await _formLoader.loadChildOptions();

    if (mounted && _selectedChildId == null && children.isNotEmpty) {
      setState(() {
        _selectedChildId = children.first.id;
      });
    }

    return children;
  }

  Future<void> _pickDate({
    required DateTime initialDate,
    required ValueChanged<DateTime> onDateSelected,
  }) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now(),
    );

    if (picked == null || !mounted) return;

    setState(() {
      onDateSelected(picked);
    });
  }

  Future<void> _pickFromDate() async {
    await _pickDate(
      initialDate:
          _fromDate ?? DateTime.now().subtract(const Duration(days: 7)),
      onDateSelected: (picked) => _fromDate = picked,
    );
  }

  Future<void> _pickToDate() async {
    await _pickDate(
      initialDate: _toDate ?? DateTime.now(),
      onDateSelected: (picked) => _toDate = picked,
    );
  }

  Future<void> _save() async {
    final validationMessage = SpecialistReportFormHelpers.validateSubmission(
      childId: _selectedChildId,
      fromDate: _fromDate,
      toDate: _toDate,
    );

    if (validationMessage != null) {
      _showSnackBar(validationMessage);
      return;
    }

    setState(() => _saving = true);

    try {
      await _formLoader.generateProgressReport(
        childId: _selectedChildId!,
        fromDate: _fromDate!,
        toDate: _toDate!,
      );

      if (!mounted) return;

      _showSnackBar('تم إنشاء التقرير بنجاح');
      Navigator.of(context).pop(true);
    } on SpecialistReportFormException catch (error) {
      if (!mounted) return;
      _showSnackBar(error.message);
    } on ApiError catch (error) {
      if (!mounted) return;
      _showSnackBar(error.getDisplayMessage());
    } catch (_) {
      if (!mounted) return;
      _showSnackBar('تعذر إنشاء التقرير');
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  void _selectChild(String? childId) {
    setState(() {
      _selectedChildId = childId;
    });
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<ChildOption>>(
      future: _childrenFuture,
      builder: (context, snapshot) {
        final children = snapshot.data ?? const [];
        final hasRange = _fromDate != null && _toDate != null;

        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          appBar: AppBar(
            title: const Text('تقرير تقدم علاجي'),
            centerTitle: true,
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const SpecialistReportFormHeroCard(),
              const SizedBox(height: 14),
              const SpecialistReportFormSteps(),
              const SizedBox(height: 14),
              SpecialistReportFormFieldsSection(
                children: children,
                connectionState: snapshot.connectionState,
                selectedChildId: _selectedChildId,
                fromDate: _fromDate,
                toDate: _toDate,
                onChildChanged: _selectChild,
                onPickFromDate: _pickFromDate,
                onPickToDate: _pickToDate,
              ),
              if (children.isNotEmpty && hasRange) ...[
                const SizedBox(height: 14),
                SpecialistReportPeriodSummaryCard(
                  fromDate: _fromDate!,
                  toDate: _toDate!,
                ),
              ],
              const SizedBox(height: 14),
              const SpecialistReportFormInfoCard(),
              const SizedBox(height: 18),
              SpecialistPrimaryButton(
                label: _saving ? 'جارٍ التوليد...' : 'توليد التقرير الآن',
                icon: Icons.auto_awesome_rounded,
                onPressed: () {
                  if (_saving || children.isEmpty) return;
                  _save();
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
