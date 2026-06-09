import 'dart:async';

import 'package:rafiq_app/core/services/auth_storage.dart';
import 'package:rafiq_app/core/services/signalr_service.dart';
import 'package:rafiq_app/features/guardian/data/models/guardian_chat_data.dart';
import 'package:rafiq_app/features/guardian/presentation/cubit/chats/guardian_chats_cubit.dart';
import 'package:rafiq_app/features/guardian/presentation/cubit/chats/guardian_chats_state.dart';
import 'package:rafiq_app/features/guardian/presentation/mappers/message_item_mapper.dart';

class ChatsRealtimeController {
  ChatsRealtimeController({
    required AuthStorage authStorage,
    required SignalRService signalRService,
    required GuardianChatsCubit cubit,
    required bool Function() isMounted,
  })  : _authStorage = authStorage,
        _signalRService = signalRService,
        _cubit = cubit,
        _isMounted = isMounted;

  final AuthStorage _authStorage;
  final SignalRService _signalRService;
  final GuardianChatsCubit _cubit;
  final bool Function() _isMounted;

  final Set<String> _joinedChildIds = <String>{};
  StreamSubscription? _messageSubscription;
  StreamSubscription? _connectionStatusSubscription;
  bool _initialized = false;

  void initialize(GuardianChatsLoaded state) {
    if (!_initialized) {
      _subscribeToRealtimeMessages();
      _subscribeToConnectionStatus();
      _initialized = true;
    }
    syncGroups(state.previews);
  }

  void syncGroups(List<GuardianChatPreview> previews) {
    final nextChildIds = previews.map((preview) => preview.child.id).toSet();

    for (final childId in _joinedChildIds.difference(nextChildIds)) {
      _signalRService.leaveChildConversationGroup(childId);
    }

    for (final childId in nextChildIds.difference(_joinedChildIds)) {
      _signalRService.joinChildConversationGroup(childId);
    }

    _joinedChildIds
      ..clear()
      ..addAll(nextChildIds);
  }

  Future<void> dispose() async {
    await _messageSubscription?.cancel();
    await _connectionStatusSubscription?.cancel();
    for (final childId in _joinedChildIds) {
      _signalRService.leaveChildConversationGroup(childId);
    }
  }

  void _subscribeToRealtimeMessages() {
    _messageSubscription = _signalRService.messageStream.listen((event) {
      final incomingChildId = event['childId']?.toString() ?? '';
      if (incomingChildId.isEmpty || !_isMounted()) return;

      final current = _cubit.state;
      if (current is! GuardianChatsLoaded) return;

      final index = current.previews
          .indexWhere((preview) => preview.child.id == incomingChildId);
      if (index == -1) return;

      final senderUserId = event['senderUserId']?.toString() ?? '';
      final currentUserId = _authStorage.getUserId() ?? '';
      final lastMessage = MessageItemMapper.fromSignalREvent(
        event: event,
        isRead: senderUserId == currentUserId,
      );

      final previews = List<GuardianChatPreview>.of(current.previews);
      previews[index] = GuardianChatPreview(
        child: previews[index].child,
        lastMessage: lastMessage,
      );
      _sortPreviews(previews);

      _cubit.updatePreviews(previews);
    });
  }

  void _subscribeToConnectionStatus() {
    _connectionStatusSubscription =
        _signalRService.connectionStatusStream.listen((connected) {
      if (connected) {
        _rejoinAllGroups();
      }
    });
  }

  void _rejoinAllGroups() {
    for (final childId in _joinedChildIds) {
      _signalRService.joinChildConversationGroup(childId);
    }
  }

  void _sortPreviews(List<GuardianChatPreview> previews) {
    previews.sort((a, b) {
      final aTime =
          a.lastMessage?.sentAtUtc ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bTime =
          b.lastMessage?.sentAtUtc ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bTime.compareTo(aTime);
    });
  }
}
