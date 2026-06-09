import 'package:rafiq_app/core/models/child.dart';
import 'package:rafiq_app/core/models/users/specialist_list_item.dart';

/// Single source of truth for child-specialist relationship queries
class ChildSpecialistRelationshipService {
  /// Get the specialist linked to a child
  static SpecialistListItem? getSpecialistForChild(
    Child? child,
    List<SpecialistListItem> specialists,
  ) {
    if (child == null) {
      return null;
    }

    final specialistProfileId = child.specialistProfileId?.trim() ?? '';
    if (specialistProfileId.isEmpty) {
      return null;
    }

    for (final specialist in specialists) {
      if (specialist.specialistProfileId.trim() == specialistProfileId) {
        return specialist;
      }
    }

    return null;
  }

  /// Get all children linked to a specialist
  static List<Child> getChildrenForSpecialist(
    SpecialistListItem? specialist,
    List<Child> children,
  ) {
    if (specialist == null) {
      return const [];
    }

    final specialistProfileId = specialist.specialistProfileId.trim();
    return children
        .where(
          (child) =>
              (child.specialistProfileId?.trim() ?? '') == specialistProfileId,
        )
        .toList(growable: false);
  }

  /// Get the specialist name for a child with fallback
  static String getSpecialistNameForChild(
    Child child,
    List<SpecialistListItem> specialists,
  ) {
    final specialist = getSpecialistForChild(child, specialists);
    if (specialist != null && specialist.fullName.trim().isNotEmpty) {
      return specialist.fullName;
    }
    return 'غير محدد';
  }

  /// Check if a child has a linked specialist
  static bool hasLinkedSpecialist(
    Child child,
    List<SpecialistListItem> specialists,
  ) {
    return getSpecialistForChild(child, specialists) != null;
  }

  /// Get specialist with most children assignments (for preferred selection)
  static SpecialistListItem? getPreferredSpecialistForAssignment(
    List<SpecialistListItem> specialists,
    List<Child> children,
  ) {
    for (final specialist in specialists) {
      if (getChildrenForSpecialist(specialist, children).isNotEmpty) {
        return specialist;
      }
    }

    if (specialists.isEmpty) {
      return null;
    }

    return specialists.first;
  }

  /// Check if specialist has any linked children
  static bool specialistHasChildren(
    SpecialistListItem specialist,
    List<Child> children,
  ) {
    return getChildrenForSpecialist(specialist, children).isNotEmpty;
  }

  /// Get all specialists who have linked children
  static List<SpecialistListItem> getSpecialistsWithChildren(
    List<SpecialistListItem> specialists,
    List<Child> children,
  ) {
    return specialists
        .where((specialist) => specialistHasChildren(specialist, children))
        .toList(growable: false);
  }
}
