import 'dart:async';
import 'package:rafiq_app/core/models/chat/message_item.dart';
import 'package:rafiq_app/core/services/messages_service.dart';
import 'package:rafiq_app/core/services/signalr_service.dart';
import 'package:rafiq_app/features/guardian/presentation/mappers/chat_message_mapper.dart';

class ChatController {
  ChatController({
    required this.childId,
    required this.messagesService,
    required this.signalRService,
    required this.onMessageReceived,
  });

  final String childId;
  final MessagesService messagesService;
  final SignalRService signalRService;
  final Function(MessageItem) onMessageReceived;

  StreamSubscription? _messageSubscription;

  Future<List<MessageItem>> loadHistory() async {
    try {
      final result = await messagesService.getMessagesByChild(
        childId: childId,
        pageSize: 100,
      );

      final messages = [...result.items];
      messages.sort((a, b) => a.sentAtUtc.compareTo(b.sentAtUtc));
      return messages;
    } catch (_) {
      return [];
    }
  }

  Future<void> initialize() async {
    await signalRService.connect();
    await signalRService.joinChildGroup(childId);

    _messageSubscription = signalRService.messageStream.listen((event) {
      final eventChildId = event['childId']?.toString() ?? '';

      if (eventChildId != childId) return;

      final incoming = ChatMessageMapper.fromSignalREvent(event);
      onMessageReceived(incoming);
    });
  }

  Future<void> dispose() async {
    await _messageSubscription?.cancel();
    await signalRService.leaveChildGroup(childId);
  }
}
