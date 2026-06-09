import 'package:rafiq_app/core/models/chat/message_item.dart';

class ChatMessageMapper {
  static MessageItem fromSignalREvent(Map<String, dynamic> event) {
    return MessageItem(
      id: event['id']?.toString() ?? '',
      childId: event['childId']?.toString() ?? '',
      senderUserId: event['senderUserId']?.toString() ?? '',
      receiverUserId: event['receiverUserId']?.toString() ?? '',
      content: event['content']?.toString() ?? '',
      isRead: false,
      sentAtUtc: DateTime.tryParse(event['sentAtUtc']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}
