import 'dart:io';
import 'package:flutter/material.dart';
import 'package:rafiq_app/core/theme/app_colors.dart';
import 'package:rafiq_app/core/extensions/theme_extensions.dart';
import 'package:rafiq_app/features/guardian/data/models/guardian_chat_item.dart';

class GuardianChatListItem extends StatelessWidget {
  const GuardianChatListItem({
    super.key,
    required this.item,
    required this.onTap,
  });

  final GuardianChatItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: GuardianChatTile(item: item),
      ),
    );
  }
}

class GuardianChatTile extends StatelessWidget {
  const GuardianChatTile({
    super.key,
    required this.item,
  });

  final GuardianChatItem item;

  ImageProvider<Object>? _resolveImageProvider(String? value) {
    final url = value?.trim();
    if (url == null || url.isEmpty) return null;

    if (url.startsWith('http://') || url.startsWith('https://')) {
      return NetworkImage(url);
    }

    final file = File(url);
    if (file.existsSync()) {
      return FileImage(file);
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final hasUnread = item.unreadCount > 0 || item.highlighted;
    final imageProvider = _resolveImageProvider(item.avatarUrl);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: hasUnread
            ? (context.isDarkMode
                ? const Color(0xFF173131)
                : const Color(0xFFE9F7F6))
            : context.adaptiveSurface,
        borderRadius: BorderRadius.circular(22),
        border: hasUnread
            ? Border.all(
                color: AppColor.primaryColor.withValues(alpha: 0.15),
                width: 1,
              )
            : Border.all(
                color: context.isDarkMode
                    ? Colors.white.withValues(alpha: 0.05)
                    : Colors.black.withValues(alpha: 0.03),
                width: 1,
              ),
        boxShadow: [
          BoxShadow(
            color: AppColor.black.withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: context.isDarkMode
                        ? const Color(0xFF262626)
                        : Colors.white,
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: CircleAvatar(
                  radius: 28,
                  backgroundColor: context.isDarkMode
                      ? const Color(0xFF1E293B)
                      : const Color(0xFFE8F4F3),
                  backgroundImage: imageProvider,
                  child: imageProvider == null
                      ? Icon(
                          Icons.medical_services_rounded,
                          color: AppColor.primaryColor,
                          size: 28,
                        )
                      : null,
                ),
              ),
              if (item.online)
                Positioned(
                  bottom: 2,
                  right: 2,
                  child: Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: const Color(0xFF22C55E),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: context.isDarkMode
                            ? const Color(0xFF2E2E2E)
                            : Colors.white,
                        width: 2,
                      ),
                    ),
                  ),
                ),
              if (item.unreadCount > 0)
                Positioned(
                  left: -2,
                  top: -2,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: AppColor.primaryColor,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: context.isDarkMode
                            ? const Color(0xFF2E2E2E)
                            : Colors.white,
                        width: 1.5,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${item.unreadCount}',
                      style: const TextStyle(
                        color: AppColor.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: context.isDarkMode
                            ? Colors.white.withValues(alpha: 0.08)
                            : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        item.time,
                        style: TextStyle(
                          color: context.adaptiveTextSecondary,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Expanded(
                      child: Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontWeight:
                              hasUnread ? FontWeight.w900 : FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  item.role,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColor.primaryColor.withValues(alpha: .85),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  item.preview,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color: hasUnread
                        ? context.adaptiveTextPrimary
                        : context.adaptiveTextSecondary,
                    fontSize: 13,
                    fontWeight: hasUnread ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
