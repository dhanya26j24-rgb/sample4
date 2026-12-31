import 'dart:convert';

import 'package:uuid/uuid.dart';

import '../models/user_account.dart';
import '../repositories/auth_repository.dart';

class AuthenticationException implements Exception {
  const AuthenticationException(this.message, {this.code = 'auth_error'});

  final String message;
  final String code;

  @override
  String toString() => message;
}

class AuthenticationService {
  AuthenticationService({
    AuthRepository? repository,
    Uuid? uuid,
  })  : _repository = repository ?? const AuthRepository(),
        _uuid = uuid ?? const Uuid();

  final AuthRepository _repository;
  final Uuid _uuid;

  /// Registers a new user account with validation and duplicate checks.
  Future<UserAccount> register({
    required String name,
    required String username,
    required String email,
    required String phone,
    required String password,
    required String confirmPassword,
  }) async {
    final cleanName = name.trim();
    final cleanUsername = username.trim().toLowerCase();
    final cleanEmail = email.trim().toLowerCase();
    final cleanPhone = phone.trim();

    if (cleanName.length < 2) {
      throw const AuthenticationException(
        'Please enter a valid full name.',
        code: 'invalid_name',
      );
    }
    if (cleanUsername.length < 4 ||
        !RegExp(r'^[a-z0-9._-]+$').hasMatch(cleanUsername)) {
      throw const AuthenticationException(
        'Username must be at least 4 characters (letters, numbers, ., _, -).',
        code: 'invalid_username',
      );
    }
    if (!RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$').hasMatch(cleanEmail)) {
      throw const AuthenticationException(
        'Please enter a valid email address.',
        code: 'invalid_email',
      );
    }
    final digitsOnly = cleanPhone.replaceAll(RegExp(r'\D'), '');
    if (digitsOnly.length < 10 || digitsOnly.length > 15) {
      throw const AuthenticationException(
        'Please enter a valid phone number (10–15 digits).',
        code: 'invalid_phone',
      );
    }
    if (password.length < 8 ||
        !RegExp(r'[A-Z]').hasMatch(password) ||
        !RegExp(r'[0-9]').hasMatch(password)) {
      throw const AuthenticationException(
        'Password must be at least 8 characters with an uppercase letter and a number.',
        code: 'weak_password',
      );
    }
    if (password != confirmPassword) {
      throw const AuthenticationException(
        'Passwords do not match.',
        code: 'password_mismatch',
      );
    }

    final users = await _repository.fetchUsers();

    if (users.any((u) => u.username.toLowerCase() == cleanUsername)) {
      throw const AuthenticationException(
        'An account with this username already exists.',
        code: 'duplicate_username',
      );
    }
    if (users.any((u) => u.email.toLowerCase() == cleanEmail)) {
      throw const AuthenticationException(
        'An account with this email address already exists.',
        code: 'duplicate_email',
      );
    }

    final newUser = UserAccount(
      id: _uuid.v4(),
      name: cleanName,
      username: cleanUsername,
      email: cleanEmail,
      phone: cleanPhone,
      passwordHash: _hashPassword(password),
      createdAt: DateTime.now(),
    );

    await _repository.saveUsers([...users, newUser]);
    await _repository.saveSession(newUser.id);
    return newUser;
  }

  /// Authenticates an existing user with username and password.
  Future<UserAccount> login({
    required String username,
    required String password,
    bool rememberMe = false,
  }) async {
    final cleanUsername = username.trim().toLowerCase();

    if (cleanUsername.isEmpty || password.isEmpty) {
      throw const AuthenticationException(
        'Username and password are required.',
        code: 'missing_credentials',
      );
    }

    final users = await _repository.fetchUsers();
    final match = users.where(
      (u) => u.username.toLowerCase() == cleanUsername,
    );

    if (match.isEmpty) {
      throw const AuthenticationException(
        'Invalid username or password.',
        code: 'invalid_credentials',
      );
    }

    final user = match.first;
    if (user.passwordHash != _hashPassword(password)) {
      throw const AuthenticationException(
        'Invalid username or password.',
        code: 'invalid_credentials',
      );
    }

    await _repository.saveSession(user.id);
    await _repository.saveRememberedUsername(rememberMe ? cleanUsername : null);
    return user;
  }

  Future<UserAccount?> getCurrentUser() async {
    final sessionId = await _repository.getSessionUserId();
    if (sessionId == null) return null;

    final users = await _repository.fetchUsers();
    for (final user in users) {
      if (user.id == sessionId) return user;
    }
    return null;
  }

  Future<String?> getRememberedUsername() {
    return _repository.getRememberedUsername();
  }

  Future<void> logout() async {
    await _repository.clearSession();
  }

  /// Lightweight deterministic hash for local demo authentication.
  /// Replace with a server-side salted hash (e.g. Argon2/bcrypt) in production.
  String _hashPassword(String password) {
    const salt = 'scheduva_local_salt_v1';
    final bytes = utf8.encode('$salt:$password');
    return base64Url.encode(bytes);
  }
}
