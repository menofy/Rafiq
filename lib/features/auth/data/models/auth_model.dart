import '../../domain/entities/auth_entity.dart';

class AuthModel extends AuthEntity {
  const AuthModel({
    required super.userId,
    required super.fullName,
    required super.email,
    required super.role,
    required super.accessToken,
    required super.refreshToken,
    super.isProfileComplete,
  });

  factory AuthModel.fromJson(Map<String, dynamic> json) {
    return AuthModel(
      userId: json['userId']?.toString() ?? '',
      fullName: json['fullName']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      role: AuthRoleMapper.fromStorage(json['role']?.toString() ?? 'guardian'),
      accessToken: json['accessToken']?.toString() ?? '',
      refreshToken: json['refreshToken']?.toString() ?? '',
      isProfileComplete: json['isProfileComplete'] as bool? ?? true,
    );
  }

  factory AuthModel.fromEntity(AuthEntity entity) {
    return AuthModel(
      userId: entity.userId,
      fullName: entity.fullName,
      email: entity.email,
      role: entity.role,
      accessToken: entity.accessToken,
      refreshToken: entity.refreshToken,
      isProfileComplete: entity.isProfileComplete,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'fullName': fullName,
      'email': email,
      'role': role.storageValue,
      'accessToken': accessToken,
      'refreshToken': refreshToken,
      'isProfileComplete': isProfileComplete,
    };
  }
}
