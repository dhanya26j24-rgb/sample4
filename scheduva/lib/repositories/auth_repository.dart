import 'package:sqflite/sqflite.dart';

import '../models/user_account.dart';
import '../storage/app_database.dart';
import '../storage/local_storage.dart';

class AuthRepository {
  AuthRepository({
    AppDatabase? database,
    LocalStorage? storage,
  })  : _database = database ?? AppDatabase.instance,
        _storage = storage ?? const LocalStorage();

  static const String _sessionUserIdKey = 'scheduva_session_user_id';
  static const String _rememberedUsernameKey = 'scheduva_remembered_username';

  final AppDatabase _database;
  final LocalStorage _storage;

  Future<void> insertUser(UserAccount user) async {
    final db = await _database.database;
    await db.insert(
      AppDatabase.usersTable,
      user.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<UserAccount?> findByUsername(String username) async {
    final db = await _database.database;
    final rows = await db.query(
      AppDatabase.usersTable,
      where: 'LOWER(username) = ?',
      whereArgs: [username.trim().toLowerCase()],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return UserAccount.fromMap(rows.first);
  }

  Future<UserAccount?> findByEmail(String email) async {
    final db = await _database.database;
    final rows = await db.query(
      AppDatabase.usersTable,
      where: 'LOWER(email) = ?',
      whereArgs: [email.trim().toLowerCase()],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return UserAccount.fromMap(rows.first);
  }

  Future<UserAccount?> findById(String id) async {
    final db = await _database.database;
    final rows = await db.query(
      AppDatabase.usersTable,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return UserAccount.fromMap(rows.first);
  }

  Future<List<UserAccount>> fetchUsers() async {
    final db = await _database.database;
    final rows = await db.query(
      AppDatabase.usersTable,
      orderBy: 'created_at DESC',
    );
    return rows.map(UserAccount.fromMap).toList();
  }

  Future<int> updateUser(UserAccount user) async {
    final db = await _database.database;
    return db.update(
      AppDatabase.usersTable,
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  Future<int> deleteUser(String id) async {
    final db = await _database.database;
    return db.delete(
      AppDatabase.usersTable,
      where: 'id = ?',
      whereArgs: [id],
    );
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
