class MessageItem {
  final String id;
  final String childId;
  final String senderUserId;
  final String receiverUserId;
  final String content;
  final bool isRead;
  final DateTime sentAtUtc;

  MessageItem({
    required this.id,
    required this.childId,
    required this.senderUserId,
    required this.receiverUserId,
    required this.content,
    required this.isRead,
    required this.sentAtUtc,
  });

  factory MessageItem.fromJson(Map<String, dynamic> json) {
    return MessageItem(
      id: json['id']?.toString() ?? '',
      childId: json['childId']?.toString() ?? '',
      senderUserId: json['senderUserId']?.toString() ?? '',
      receiverUserId: json['receiverUserId']?.toString() ?? '',
      content: json['content']?.toString() ?? '',
      isRead: json['isRead'] as bool? ?? false,
      sentAtUtc: DateTime.parse(
        json['sentAtUtc']?.toString() ??
            DateTime.now().toUtc().toIso8601String(),
      ),
    );
  }
}
