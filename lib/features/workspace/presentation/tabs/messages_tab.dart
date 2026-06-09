import 'package:flutter/material.dart';
import 'package:rafiq_app/core/models/chat/message_item.dart';
import 'package:rafiq_app/features/workspace/helpers/workspace_formatters.dart';

import 'package:rafiq_app/features/workspace/presentation/widgets/workspace_card.dart';
import 'package:rafiq_app/features/workspace/presentation/widgets/workspace_list_with_action.dart';

class WorkspaceMessagesTab extends StatelessWidget {
  const WorkspaceMessagesTab({
    super.key,
    required this.items,
    required this.currentUserId,
    required this.onCompose,
    required this.onMarkRead,
  });

  final List<MessageItem> items;
  final String currentUserId;
  final Future<void> Function() onCompose;
  final Future<void> Function(String id) onMarkRead;

  @override
  Widget build(BuildContext context) {
    return WorkspaceListWithAction(
      title: 'الرسائل',
      buttonLabel: 'إرسال رسالة',
      onTap: onCompose,
      emptyTitle: 'لا توجد رسائل',
      emptySubtitle: 'ابدأ محادثة جديدة.',
      children: items.map((item) {
        return WorkspaceCard(
          title: item.senderUserId == currentUserId
              ? 'رسالة مرسلة'
              : 'رسالة واردة',
          lines: [
            item.content,
            formatWorkspaceDateTime(item.sentAtUtc),
          ],
          footer: OutlinedButton(
            onPressed: item.isRead ? null : () => onMarkRead(item.id),
            child: Text(item.isRead ? 'مقروءة' : 'تحديد كمقروءة'),
          ),
        );
      }).toList(),
    );
  }
}
