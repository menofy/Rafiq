import 'package:flutter/material.dart';
import 'package:rafiq_app/features/guardian/data/models/guardian_chat_data.dart';
import 'package:rafiq_app/features/guardian/data/models/guardian_chat_item.dart';
import 'package:rafiq_app/features/guardian/presentation/cubit/chats/guardian_chats_state.dart';

class ChatPreviewMapper {
  static GuardianChatItem map(
    GuardianChatPreview preview,
    GuardianChatsLoaded state,
  ) {
    final item = preview.lastMessage;
    final specialistProfileId = preview.child.specialistProfileId ?? '';
    final specialist = state.directory.byProfileId[specialistProfileId];

    return GuardianChatItem(
      name: specialist?.fullName ?? 'د. الأخصائي المتابع',
      role: specialist?.specialization ?? 'الطفل: ${preview.child.fullName}',
      preview: item?.content ?? 'ابدأ محادثة جديدة',
      time: item == null
          ? '--:--'
          : '${item.sentAtUtc.hour}:${item.sentAtUtc.minute.toString().padLeft(2, '0')}',
      icon: Icons.medical_services_outlined,
      online: specialist != null,
      highlighted: item != null && !item.isRead,
      unreadCount: item != null && !item.isRead ? 1 : 0,
      avatarUrl: specialist?.profileImageUrl,
    );
  }
}
