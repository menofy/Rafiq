import 'package:flutter/material.dart';

class GuardianChatItem {
  const GuardianChatItem({
    required this.name,
    required this.role,
    required this.preview,
    required this.time,
    required this.icon,
    this.online = false,
    this.highlighted = false,
    this.unreadCount = 0,
    this.avatarUrl,
  });

  final String name;
  final String role;
  final String preview;
  final String time;
  final IconData icon;
  final bool online;
  final bool highlighted;
  final int unreadCount;
  final String? avatarUrl;
}
