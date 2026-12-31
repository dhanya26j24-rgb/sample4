import 'package:flutter/foundation.dart';

import '../models/user_account.dart';
import '../services/authentication_service.dart';

/// Manages the active authenticated user session across the app.
class SessionProvider extends ChangeNotifier {
  SessionProvider({AuthenticationService? authService})
      : _authService = authService ?? AuthenticationService();

  final AuthenticationService _authService;

  UserAccount? _currentUser;
  bool _isRestoring = false;
  bool _isInitialized = false;

  UserAccount? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isRestoring => _isRestoring;
  bool get isInitialized => _isInitialized;

  /// Restores the persisted session from storage and validates it against SQLite.
  Future<bool> restoreSession() async {
    _isRestoring = true;
    notifyListeners();

    try {
      final user = await _authService.getCurrentUser();
      if (user == null) {
        // Clear any stale session pointer if the user no longer exists.
        await _authService.logout();
        _currentUser = null;
      } else {
        _currentUser = user;
      }
    } catch (_) {
      await _authService.logout();
      _currentUser = null;
    } finally {
      _isRestoring = false;
      _isInitialized = true;
      notifyListeners();
    }

    return isAuthenticated;
  }

  void setUser(UserAccount user) {
    _currentUser = user;
    _isInitialized = true;
    notifyListeners();
  }

  /// Clears the persisted session and resets in-memory authentication state.
  Future<void> logout() async {
    await _authService.logout();
    _currentUser = null;
    notifyListeners();
  }
}
