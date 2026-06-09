import 'package:flutter/material.dart';

Future<bool> showDeleteChildConfirmation(
  BuildContext context, {
  required String childName,
}) async {
  final confirm = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('حذف الطفل'),
      content: Text('هل تريد حذف $childName؟'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('إلغاء'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('حذف'),
        ),
      ],
    ),
  );

  return confirm == true;
}
