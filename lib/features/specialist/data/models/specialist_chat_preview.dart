import 'package:rafiq_app/core/models/child.dart';
import 'package:rafiq_app/core/models/chat/message_item.dart';

class SpecialistChatPreview {
  const SpecialistChatPreview({
    required this.child,
    required this.lastMessage,
    required this.unreadCount,
  });

  final Child child;
  final MessageItem? lastMessage;
  final int unreadCount;
}
