import 'package:equatable/equatable.dart';

class AuthEntity extends Equatable {
  const AuthEntity({
    required this.userId,
    required this.fullName,
    required this.email,
    required this.role,
    required this.accessToken,
    required this.refreshToken,
    this.isProfileComplete = true,
  });

  final String userId;
  final String fullName;
  final String email;
  final AuthRole role;
  final String accessToken;
  final String refreshToken;
  final bool isProfileComplete;

  @override
  List<Object?> get props => [
        userId,
        fullName,
        email,
        role,
        accessToken,
        refreshToken,
        isProfileComplete,
      ];
}

enum AuthRole { guardian, specialist, admin }

extension AuthRoleMapper on AuthRole {
  String get storageValue => switch (this) {
        AuthRole.guardian => 'guardian',
        AuthRole.specialist => 'specialist',
        AuthRole.admin => 'admin',
      };

  String get arabicLabel => switch (this) {
        AuthRole.guardian => 'ولي أمر',
        AuthRole.specialist => 'أخصائي',
        AuthRole.admin => 'أدمن',
      };

  static AuthRole fromStorage(String value) {
    return switch (value.toLowerCase()) {
      'specialist' => AuthRole.specialist,
      'admin' => AuthRole.admin,
      _ => AuthRole.guardian,
    };
  }
}
