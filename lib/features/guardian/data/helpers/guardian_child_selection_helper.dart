import 'package:rafiq_app/core/models/child.dart';

class GuardianChildSelectionHelper {
  static Child? resolveSelectedChild({
    required List<Child> children,
    required String? selectedChildId,
  }) {
    final selectedId = selectedChildId?.trim();

    if (selectedId != null && selectedId.isNotEmpty) {
      for (final child in children) {
        if (child.id.trim() == selectedId) {
          return child;
        }
      }
    }

    return children.isEmpty ? null : children.first;
  }

  static String? resolveSelectedChildId({
    required List<Child> children,
    required String? selectedChildId,
  }) {
    final currentSelectedId = selectedChildId?.trim();

    if (currentSelectedId != null && currentSelectedId.isNotEmpty) {
      final matchedCurrent = children.any(
        (child) => child.id.trim() == currentSelectedId,
      );

      if (matchedCurrent) {
        return currentSelectedId;
      }
    }

    return children.isNotEmpty ? children.first.id : null;
  }
}
