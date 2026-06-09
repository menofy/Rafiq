import 'package:flutter/material.dart';
import 'package:rafiq_app/core/models/chat/message_item.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';

class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.item,
    required this.currentUserId,
  });

  final MessageItem item;
  final String currentUserId;

  @override
  Widget build(BuildContext context) {
    final bool mine = item.senderUserId.trim() == currentUserId.trim();
    final time =
        '${item.sentAtUtc.hour.toString().padLeft(2, '0')}:${item.sentAtUtc.minute.toString().padLeft(2, '0')}';

    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * .72,
        ),
        decoration: BoxDecoration(
          color: mine ? AppColor.primaryColor : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(mine ? 18 : 4),
            bottomRight: Radius.circular(mine ? 4 : 18),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 3),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment:
              mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(
              item.content,
              style: TextStyle(
                color: mine ? Colors.white : Colors.black87,
                fontSize: 14,
                height: 1.5,
              ),
              textAlign: TextAlign.right,
            ),
            const SizedBox(height: 4),
            Text(
              time,
              style: TextStyle(
                color: mine ? Colors.white70 : Colors.grey,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
