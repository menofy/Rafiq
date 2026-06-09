import 'package:rafiq_app/core/models/child.dart';
import 'package:rafiq_app/features/guardian/data/helpers/guardian_scope_resolver.dart';
import 'package:rafiq_app/features/guardian/data/models/guardian_chat_data.dart';

sealed class GuardianChatsState {}

class GuardianChatsInitial extends GuardianChatsState {}

class GuardianChatsLoading extends GuardianChatsState {}

class GuardianChatsLoaded extends GuardianChatsState {
  final List<Child> children;
  final GuardianSpecialistDirectory directory;
  final List<GuardianChatPreview> previews;
  final Map<String, String> resolvedSpecialistUserIds;
  final String? selectedChildId;

  GuardianChatsLoaded({
    required this.children,
    required this.directory,
    required this.previews,
    required this.resolvedSpecialistUserIds,
    this.selectedChildId,
  });

  GuardianChatsLoaded copyWith({
    List<Child>? children,
    GuardianSpecialistDirectory? directory,
    List<GuardianChatPreview>? previews,
    Map<String, String>? resolvedSpecialistUserIds,
    String? selectedChildId,
    bool clearSelectedChild = false,
  }) {
    return GuardianChatsLoaded(
      children: children ?? this.children,
      directory: directory ?? this.directory,
      previews: previews ?? this.previews,
      resolvedSpecialistUserIds:
          resolvedSpecialistUserIds ?? this.resolvedSpecialistUserIds,
      selectedChildId:
          clearSelectedChild ? null : selectedChildId ?? this.selectedChildId,
    );
  }
}

class GuardianChatsError extends GuardianChatsState {}
