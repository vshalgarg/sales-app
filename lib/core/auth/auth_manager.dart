import 'dart:async';
import 'package:flutter/material.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import '../../app/navigation/app_navigator.dart';
import '../storage/app_storage.dart';
import 'auth.dart';

class AuthManager with WidgetsBindingObserver {
  static final AuthManager _instance = AuthManager._internal();

  factory AuthManager() => _instance;

  AuthManager._internal();

  Timer? _expiryTimer;

  bool _isInitialized = false;
  bool _isLoggingOut = false;

  void initialize() {
    if (_isInitialized) return;

    _isInitialized = true;
    WidgetsBinding.instance.addObserver(this);
  }

  Future<void> checkToken() async {
    final isValid = await AuthService.isTokenValid();

    if (!isValid) {
      await logout();
      return;
    }

    await _scheduleTokenExpiry();
  }

  Future<void> _scheduleTokenExpiry() async {
    _expiryTimer?.cancel();

    try {
      final token = await AppStorage.getToken();

      if (token == null || token.isEmpty) return;

      final expiryDate = JwtDecoder.getExpirationDate(token);
      final duration = expiryDate.difference(DateTime.now());

      if (duration.isNegative || duration == Duration.zero) {
        await logout();
        return;
      }

      _expiryTimer = Timer(duration, () async {
        await logout();
      });
    } catch (e) {
      debugPrint('Token expiry scheduling failed: $e');
      await logout();
    }
  }

  // Called by ApiProvider when an authenticated request returns 401.
  Future<void> handleUnauthorized() async {
    if (_isLoggingOut) return;

    final token = await AppStorage.getToken();

    // Another request may already have logged the user out.
    if (token == null || token.isEmpty) return;

    await logout();
  }

  Future<void> logout() async {
    if (_isLoggingOut) return;

    _isLoggingOut = true;

    try {
      _expiryTimer?.cancel();
      _expiryTimer = null;

      await AppStorage.logout();

      AppNavigator.openLogin();
    } finally {
      _isLoggingOut = false;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      checkToken();
    }
  }

  void dispose() {
    _expiryTimer?.cancel();
    _expiryTimer = null;

    WidgetsBinding.instance.removeObserver(this);
    _isInitialized = false;
  }
}
