import 'package:flutter/material.dart';
import 'package:rafiq_app/core/api/api_error.dart';
import 'package:rafiq_app/core/services/account_service.dart';

Future<void> showSpecialistChangePasswordDialog(
  BuildContext context, {
  required AccountService accountService,
}) {
  final current = TextEditingController();
  final newPass = TextEditingController();
  final confirm = TextEditingController();

  return showDialog(
    context: context,
    builder: (_) => _ChangePasswordDialog(
      currentController: current,
      newPasswordController: newPass,
      confirmController: confirm,
      accountService: accountService,
    ),
  );
}

class _ChangePasswordDialog extends StatefulWidget {
  const _ChangePasswordDialog({
    required this.currentController,
    required this.newPasswordController,
    required this.confirmController,
    required this.accountService,
  });

  final TextEditingController currentController;
  final TextEditingController newPasswordController;
  final TextEditingController confirmController;
  final AccountService accountService;

  @override
  State<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  bool _isLoading = false;

  Future<void> _handleChangePassword() async {
    final current = widget.currentController.text.trim();
    final newPass = widget.newPasswordController.text.trim();
    final confirm = widget.confirmController.text.trim();

    if (current.isEmpty || newPass.isEmpty || confirm.isEmpty) {
      _showSnackBar('يرجى استكمال جميع الحقول');
      return;
    }

    if (newPass != confirm) {
      _showSnackBar('كلمتا المرور غير متطابقتين');
      return;
    }

    setState(() => _isLoading = true);

    try {
      await widget.accountService.changePassword(
        currentPassword: current,
        newPassword: newPass,
        confirmNewPassword: confirm,
      );

      if (!mounted) return;

      Navigator.pop(context);

      _showSnackBar('تم تغيير كلمة المرور');
    } on ApiError catch (e) {
      _showSnackBar(e.getDisplayMessage());
    } catch (_) {
      _showSnackBar('تعذر تغيير كلمة المرور');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    widget.currentController.dispose();
    widget.newPasswordController.dispose();
    widget.confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('تغيير كلمة المرور'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: widget.currentController,
            obscureText: true,
            enabled: !_isLoading,
            decoration: const InputDecoration(
              labelText: 'كلمة المرور الحالية',
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: widget.newPasswordController,
            obscureText: true,
            enabled: !_isLoading,
            decoration: const InputDecoration(
              labelText: 'كلمة المرور الجديدة',
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: widget.confirmController,
            obscureText: true,
            enabled: !_isLoading,
            decoration: const InputDecoration(
              labelText: 'تأكيد كلمة المرور',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.pop(context),
          child: const Text('إلغاء'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _handleChangePassword,
          child: _isLoading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('حفظ'),
        )
      ],
    );
  }
}
