import '../core/database/tables/user_table.dart';

class UserModel {
  final int? id;
  final String name;
  final String? email;
  final String? password;
  final String? googleId;
  final String authProvider;
  final String? avatarUrl;
  final String? emailVerifiedAt;
  final String? rememberToken;
  final String? createdAt;
  final String? updatedAt;

  const UserModel({
    this.id,
    required this.name,
    this.email,
    this.password,
    this.googleId,
    this.authProvider = 'email',
    this.avatarUrl,
    this.emailVerifiedAt,
    this.rememberToken,
    this.createdAt,
    this.updatedAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map[UserTable.colId] as int?,
      name: (map[UserTable.colName] as String?) ?? '',
      email: map[UserTable.colEmail] as String?,
      password: map[UserTable.colPassword] as String?,
      googleId: map[UserTable.colGoogleId] as String?,
      authProvider: (map[UserTable.colAuthProvider] as String?) ?? 'email',
      avatarUrl: map[UserTable.colAvatarUrl] as String?,
      emailVerifiedAt: map[UserTable.colEmailVerifiedAt] as String?,
      rememberToken: map[UserTable.colRememberToken] as String?,
      createdAt: map[UserTable.colCreatedAt] as String?,
      updatedAt: map[UserTable.colUpdatedAt] as String?,
    );
  }

  Map<String, dynamic> toMap({bool includeId = false}) {
    return {
      if (includeId && id != null) UserTable.colId: id,
      UserTable.colName: name,
      UserTable.colEmail: email,
      UserTable.colPassword: password,
      UserTable.colGoogleId: googleId,
      UserTable.colAuthProvider: authProvider,
      UserTable.colAvatarUrl: avatarUrl,
      UserTable.colEmailVerifiedAt: emailVerifiedAt,
      UserTable.colRememberToken: rememberToken,
      UserTable.colCreatedAt: createdAt,
      UserTable.colUpdatedAt: updatedAt,
    };
  }
}
