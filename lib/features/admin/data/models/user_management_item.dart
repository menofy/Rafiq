bool _readBoolValue(dynamic value, {bool fallback = false}) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  if (value is String) {
    final normalized = value.trim().toLowerCase();
    if (normalized == 'true' || normalized == '1') return true;
    if (normalized == 'false' || normalized == '0') return false;
  }
  return fallback;
}

List<String> _readStringList(dynamic value) {
  if (value is List) {
    return value.map((item) => item.toString()).toList(growable: false);
  }
  if (value is String && value.trim().isNotEmpty) {
    return value
        .split(',')
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList(growable: false);
  }
  return const <String>[];
}

class UserManagementItem {
  final String userId;
  final String email;
  final bool isActive;
  final List<String> roles;

  UserManagementItem({
    required this.userId,
    required this.email,
    required this.isActive,
    required this.roles,
  });

  factory UserManagementItem.fromJson(Map<String, dynamic> json) {
    return UserManagementItem(
      userId: json['userId']?.toString() ?? json['id']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      isActive: _readBoolValue(
        json['isActive'] ?? json['active'],
      ),
      roles: _readStringList(json['roles'] ?? json['userRoles']),
    );
  }
}
