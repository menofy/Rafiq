import 'package:flutter/material.dart';
import 'package:rafiq_app/core/models/users/specialist_list_item.dart';
import 'package:rafiq_app/core/theme/app_tokens.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';

Future<SpecialistListItem?> showSpecialistPickerSheet(
  BuildContext context, {
  required List<SpecialistListItem> specialists,
}) {
  return showModalBottomSheet<SpecialistListItem>(
    context: context,
    useSafeArea: true,
    builder: (context) {
      return Directionality(
        textDirection: TextDirection.rtl,
        child: ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.md),
          itemCount: specialists.length,
          separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.xs),
          itemBuilder: (context, index) {
            final item = specialists[index];
            return ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              tileColor: context.adaptiveSurface,
              title: Text(item.fullName, textAlign: TextAlign.right),
              subtitle: Text(
                item.specialization ?? 'بدون تخصص',
                textAlign: TextAlign.right,
              ),
              onTap: () => Navigator.of(context).pop(item),
            );
          },
        ),
      );
    },
  );
}
