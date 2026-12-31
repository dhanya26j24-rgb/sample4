import 'dart:convert';

import '../models/user_account.dart';
import '../storage/local_storage.dart';

class AuthRepository {
  const AuthRepository({LocalStorage? storage})
      : _storage = storage ?? const LocalStorage();

  static const String _usersKey = 'scheduva_users';
  static const String _sessionUserIdKey = 'scheduva_session_user_id';
  static const String _rememberedUsernameKey = 'scheduva_remembered_username';

  final LocalStorage _storage;

  Future<List<UserAccount>> fetchUsers() async {
    final raw = await _storage.readString(_usersKey);
    if (raw == null || raw.isEmpty) return [];
    final List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => UserAccount.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveUsers(List<UserAccount> users) async {
    final encoded = jsonEncode(users.map((u) => u.toJson()).toList());
    await _storage.writeString(_usersKey, encoded);
  }

  Future<void> saveSession(String userId) async {
    await _storage.writeString(_sessionUserIdKey, userId);
  }

  Future<String?> getSessionUserId() async {
    return _storage.readString(_sessionUserIdKey);
  }

  Future<void> clearSession() async {
    await _storage.remove(_sessionUserIdKey);
  }

  Future<void> saveRememberedUsername(String? username) async {
    if (username == null || username.isEmpty) {
      await _storage.remove(_rememberedUsernameKey);
    } else {
      await _storage.writeString(_rememberedUsernameKey, username);
    }
  }

  Future<String?> getRememberedUsername() async {
    return _storage.readString(_rememberedUsernameKey);
  }
}
