import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:sqflite/sqflite.dart';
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
  })  : _repository = repository ?? AuthRepository(),
        _uuid = uuid ?? const Uuid();

  final AuthRepository _repository;
  final Uuid _uuid;

  /// Registers a new user account in SQLite with validation and salted SHA-256 hashing.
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

    if (await _repository.findByUsername(cleanUsername) != null) {
      throw const AuthenticationException(
        'An account with this username already exists.',
        code: 'duplicate_username',
      );
    }
    if (await _repository.findByEmail(cleanEmail) != null) {
      throw const AuthenticationException(
        'An account with this email address already exists.',
        code: 'duplicate_email',
      );
    }

    final salt = _generateSalt();
    final newUser = UserAccount(
      id: _uuid.v4(),
      name: cleanName,
      username: cleanUsername,
      email: cleanEmail,
      phone: cleanPhone,
      passwordHash: _hashPassword(password, salt),
      passwordSalt: salt,
      createdAt: DateTime.now(),
    );

    try {
      await _repository.insertUser(newUser);
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        throw const AuthenticationException(
          'An account with this username or email already exists.',
          code: 'duplicate_account',
        );
      }
      throw const AuthenticationException(
        'Could not save your account. Please try again.',
        code: 'database_error',
      );
    }

    await _repository.saveSession(newUser.id);
    return newUser;
  }

  /// Authenticates an existing user against the SQLite database.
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

    final user = await _repository.findByUsername(cleanUsername);
    if (user == null) {
      throw const AuthenticationException(
        'Invalid username or password.',
        code: 'invalid_credentials',
      );
    }

    final computedHash = _hashPassword(password, user.passwordSalt);
    if (computedHash != user.passwordHash) {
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
    return _repository.findById(sessionId);
  }

  /// Updates an existing user's profile details in SQLite.
  Future<UserAccount> updateProfile({
    required UserAccount currentUser,
    required String name,
    required String email,
    required String phone,
  }) async {
    final cleanName = name.trim();
    final cleanEmail = email.trim().toLowerCase();
    final cleanPhone = phone.trim();

    if (cleanName.length < 2) {
      throw const AuthenticationException(
        'Please enter a valid full name.',
        code: 'invalid_name',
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

    if (cleanEmail != currentUser.email.toLowerCase()) {
      final existing = await _repository.findByEmail(cleanEmail);
      if (existing != null && existing.id != currentUser.id) {
        throw const AuthenticationException(
          'An account with this email address already exists.',
          code: 'duplicate_email',
        );
      }
    }

    final updated = currentUser.copyWith(
      name: cleanName,
      email: cleanEmail,
      phone: cleanPhone,
    );
    await _repository.updateUser(updated);
    return updated;
  }

  Future<String?> getRememberedUsername() {
    return _repository.getRememberedUsername();
  }

  Future<void> logout() async {
    await _repository.clearSession();
  }

  String _generateSalt() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    return base64Url.encode(bytes);
  }

  String _hashPassword(String password, String salt) {
    final bytes = utf8.encode('$salt:$password');
    return sha256.convert(bytes).toString();
  }
}
