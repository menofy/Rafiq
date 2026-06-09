import 'package:flutter/material.dart';
import 'package:rafiq_app/shared/widgets/shared_widgets.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/shared/shared.dart';
import 'package:rafiq_app/features/specialist/data/models/models.dart';

class SpecialistChatTile extends StatelessWidget {
  const SpecialistChatTile({
    super.key,
    required this.preview,
    required this.onTap,
  });

  final SpecialistChatPreview preview;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final message = preview.lastMessage;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: SpecialistSurfaceCard(
          child: Row(
            children: [
              Stack(
                children: [
                  ChildProfileAvatar(
                    childId: preview.child.id,
                    childName: preview.child.fullName,
                    size: 48,
                  ),
                  if (preview.unreadCount > 0)
                    Positioned(
                      left: 0,
                      top: 0,
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${preview.unreadCount}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      preview.child.fullName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      message?.content ?? 'ابدأ محادثة جديدة مع ولي الأمر',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.right,
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                children: [
                  const Icon(
                    Icons.chat_bubble_outline_rounded,
                    color: Color(0xFF169B9D),
                    size: 20,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    message == null
                        ? '--:--'
                        : '${message.sentAtUtc.hour}:${message.sentAtUtc.minute.toString().padLeft(2, '0')}',
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SpecialistChatsEmptyCard extends StatelessWidget {
  const SpecialistChatsEmptyCard({super.key});

  @override
  Widget build(BuildContext context) {
    return const SpecialistSurfaceCard(
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Align(
          alignment: Alignment.centerRight,
          child: Text('لا توجد محادثات حالية مع أولياء الأمور'),
        ),
      ),
    );
  }
}
