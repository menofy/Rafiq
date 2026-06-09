import 'package:flutter/material.dart';
import 'package:rafiq_app/core/services/auth_storage.dart';
import 'package:rafiq_app/core/services/messages_service.dart';
import 'package:rafiq_app/features/guardian/presentation/pages/guardian_chat_conversation_page.dart';

import 'package:rafiq_app/features/specialist/data/models/models.dart';
import 'package:rafiq_app/features/specialist/data/helpers/specialist_scope_resolver.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/specialist_chats_widgets.dart';

class SpecialistChatsPage extends StatefulWidget {
  const SpecialistChatsPage({super.key});

  @override
  State<SpecialistChatsPage> createState() => _SpecialistChatsPageState();
}

class _SpecialistChatsPageState extends State<SpecialistChatsPage> {
  final MessagesService _messagesService = MessagesService();
  final Map<String, String> _resolvedParentUserIds = {};

  bool _loading = true;
  List<SpecialistChatPreview> _previews = [];

  @override
  void initState() {
    super.initState();
    _loadChats();
  }

  Future<void> _loadChats() async {
    setState(() => _loading = true);

    try {
      final children =
          await SpecialistScopeResolver.loadAssignedChildren(pageSize: 30);
      final currentUserId = AuthStorage().getUserId() ?? '';
      final List<SpecialistChatPreview> loaded = [];

      for (final child in children) {
        try {
          final messages = await _messagesService.getMessagesByChild(
            childId: child.id,
            pageSize: 20,
          );

          String resolvedParentUserId = '';

          for (final msg in messages.items) {
            if (msg.senderUserId != currentUserId) {
              resolvedParentUserId = msg.senderUserId;
              break;
            }

            if (msg.receiverUserId != currentUserId) {
              resolvedParentUserId = msg.receiverUserId;
              break;
            }
          }

          if (resolvedParentUserId.isNotEmpty) {
            _resolvedParentUserIds[child.parentProfileId] =
                resolvedParentUserId;
          }

          final sorted = [...messages.items]
            ..sort((a, b) => b.sentAtUtc.compareTo(a.sentAtUtc));

          loaded.add(
            SpecialistChatPreview(
              child: child,
              lastMessage: sorted.isNotEmpty ? sorted.first : null,
              unreadCount: sorted.where((e) => e.isRead == false).length,
            ),
          );
        } catch (_) {
          loaded.add(
            SpecialistChatPreview(
              child: child,
              lastMessage: null,
              unreadCount: 0,
            ),
          );
        }
      }

      loaded.sort((a, b) {
        final aDate = a.lastMessage?.sentAtUtc ?? DateTime(2000);
        final bDate = b.lastMessage?.sentAtUtc ?? DateTime(2000);
        return bDate.compareTo(aDate);
      });

      if (!mounted) return;

      setState(() {
        _previews = loaded;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _previews = [];
        _loading = false;
      });
    }
  }

  Future<void> _openChat(SpecialistChatPreview preview) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => GuardianChatConversationPage(
          childId: preview.child.id,
          childName: preview.child.fullName,
          specialistUserId:
              _resolvedParentUserIds[preview.child.parentProfileId] ?? '',
        ),
      ),
    );

    await _loadChats();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('رسائل أولياء الأمور'),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: _loadChats,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(30),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_previews.isEmpty)
              const SpecialistChatsEmptyCard()
            else
              ..._previews.map(
                (preview) => SpecialistChatTile(
                  preview: preview,
                  onTap: () => _openChat(preview),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
