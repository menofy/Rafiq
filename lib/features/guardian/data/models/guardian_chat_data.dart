import 'package:rafiq_app/core/models/child.dart';
import 'package:rafiq_app/core/models/chat/message_item.dart';
import 'package:rafiq_app/features/guardian/data/helpers/guardian_scope_resolver.dart';

class GuardianChatData {
  final List<Child> children;
  final GuardianSpecialistDirectory directory;
  final List<GuardianChatPreview> previews;
  final Map<String, String> resolvedSpecialistUserIds;

  const GuardianChatData({
    required this.children,
    required this.directory,
    required this.previews,
    required this.resolvedSpecialistUserIds,
  });
}

class GuardianChatPreview {
  final Child child;
  final MessageItem? lastMessage;

  const GuardianChatPreview({
    required this.child,
    this.lastMessage,
  });
}
