import 'dart:async';
import 'package:flutter/material.dart';
import 'package:rafiq_app/core/di/injection_container.dart';
import 'package:rafiq_app/core/api/api_error.dart';
import 'package:rafiq_app/core/models/chat/message_item.dart';
import 'package:rafiq_app/core/services/messages_service.dart';
import 'package:rafiq_app/core/services/signalr_service.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/services/auth_storage.dart';
import 'package:rafiq_app/features/guardian/presentation/widgets/guardian_shared_widgets.dart';
import 'package:rafiq_app/features/guardian/presentation/widgets/chat/message_bubble.dart';
import 'package:rafiq_app/features/guardian/presentation/widgets/chat/chat_input_bar.dart';
import 'package:rafiq_app/features/guardian/presentation/controllers/chat_controller.dart';

class GuardianChatConversationPage extends StatefulWidget {
  const GuardianChatConversationPage({
    super.key,
    required this.childId,
    required this.childName,
    required this.specialistUserId,
  });

  final String childId;
  final String childName;
  final String specialistUserId;

  @override
  State<GuardianChatConversationPage> createState() =>
      _GuardianChatConversationPageState();
}

class _GuardianChatConversationPageState
    extends State<GuardianChatConversationPage> {
  late final MessagesService _messagesService = sl<MessagesService>();
  late final SignalRService _signalRService = sl<SignalRService>();
  late final ChatController _chatController;
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<MessageItem> _messages = [];

  bool _loading = true;
  bool _sending = false;

  late final String _currentUserId;

  @override
  void initState() {
    super.initState();
    _currentUserId = AuthStorage().getUserId() ?? '';
    _chatController = ChatController(
      childId: widget.childId,
      messagesService: _messagesService,
      signalRService: _signalRService,
      onMessageReceived: _insertMessageSafely,
    );
    _initializeChat();
  }

  Future<void> _initializeChat() async {
    final messages = await _chatController.loadHistory();

    if (mounted) {
      setState(() {
        _messages = messages;
        _loading = false;
      });
      _scrollToBottom();
    }

    await _chatController.initialize();
  }

  void _insertMessageSafely(MessageItem message) {
    final exists = _messages.any(
      (e) =>
          e.id == message.id ||
          (e.content == message.content &&
              e.senderUserId == message.senderUserId &&
              (e.sentAtUtc.difference(message.sentAtUtc).inSeconds).abs() < 3),
    );

    if (exists) return;
    if (!mounted) return;

    setState(() {
      _messages.add(message);
      _messages.sort((a, b) => a.sentAtUtc.compareTo(b.sentAtUtc));
    });

    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;

      _scrollController.jumpTo(
        _scrollController.position.maxScrollExtent,
      );
    });
  }

  Future<void> _send() async {
    final text = _controller.text.trim();

    if (text.isEmpty || _sending) return;

    final receiverId = widget.specialistUserId;

    if (receiverId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر تحديد مستلم الرسالة')),
      );
      return;
    }

    _controller.clear();

    setState(() => _sending = true);

    try {
      final sentMessage = await _messagesService.sendMessage(
        childId: widget.childId,
        receiverUserId: receiverId,
        content: text,
      );

      _insertMessageSafely(sentMessage);

      if (!mounted) return;
      setState(() => _sending = false);
    } on ApiError catch (e) {
      if (!mounted) return;

      setState(() => _sending = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.getDisplayMessage())),
      );
    } catch (_) {
      if (!mounted) return;

      setState(() => _sending = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('فشل إرسال الرسالة')),
      );
    }
  }

  // Removed: _messageBubble() - Replaced with MessageBubble widget

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _chatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: const Color(0xFFF2F5F7),
      appBar: AppBar(
        backgroundColor: AppColor.primaryColor,
        elevation: 0,
        title: Text(
          widget.childName,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
              child: _loading
                  ? const GuardianLoadingStateWidget()
                  : _messages.isEmpty
                      ? const GuardianEmptyStateWidget(
                          title: 'لا توجد رسائل بعد',
                          subtitle: 'اكتب أول رسالة لبدء المحادثة مع الأخصائي.',
                          icon: Icons.chat_bubble_outline_rounded,
                        )
                      : ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.fromLTRB(14, 14, 14, 20),
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          itemCount: _messages.length,
                          itemBuilder: (_, index) => MessageBubble(
                            item: _messages[index],
                            currentUserId: _currentUserId,
                          ),
                        )),
          ChatInputBar(
            controller: _controller,
            sending: _sending,
            onSend: _send,
          ),
        ],
      ),
    );
  }
}
