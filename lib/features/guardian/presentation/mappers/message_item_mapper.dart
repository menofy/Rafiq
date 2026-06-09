import 'package:rafiq_app/core/models/chat/message_item.dart';

class MessageItemMapper {
  static MessageItem fromSignalREvent({
    required Map<String, dynamic> event,
    required bool isRead,
  }) {
    return MessageItem(
      id: event['id']?.toString() ?? '',
      childId: event['childId']?.toString() ?? '',
      senderUserId: event['senderUserId']?.toString() ?? '',
      receiverUserId: event['receiverUserId']?.toString() ?? '',
      content: event['content']?.toString() ?? '',
      isRead: isRead,
      sentAtUtc: DateTime.tryParse(event['sentAtUtc']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}
