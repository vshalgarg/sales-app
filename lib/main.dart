import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

import 'package:hisabio/app/app.dart';
import 'package:hisabio/app/di/app_providers.dart';
import 'package:hisabio/core/auth/auth_manager.dart';
import 'package:hisabio/screens/home_screen.dart';
import 'package:hisabio/screens/login_screen.dart';
import 'core/network/api_provider.dart';
import 'core/network/api_service.dart';
import 'core/storage/app_storage.dart';
import 'shared/services/loading_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await dotenv.load(fileName: ".env");
  } catch (e) {
    debugPrint('Failed to load .env: $e');
  }

  LoadingService.initialize();

  final apiProvider = ApiProvider();
  final apiService = ApiService(apiProvider);

  final token = await AppStorage.getToken();

  Widget initialScreen;

  if (token == null || token.isEmpty) {
    initialScreen = const LoginScreen();
  } else if (JwtDecoder.isExpired(token)) {
    await AppStorage.logout();
    initialScreen = const LoginScreen();
  } else {
    initialScreen = const HomeScreen();
  }

  // Restore permissions from valid JWT.
  List<dynamic> savedPermissions = [];

  if (token != null && token.isNotEmpty) {
    try {
      if (!JwtDecoder.isExpired(token)) {
        final decodedToken = JwtDecoder.decode(token);

        debugPrint('========== STARTUP JWT ==========');
        debugPrint('Token roles: ${decodedToken['roles']}');

        final permissions = decodedToken['permissions'];

        if (permissions is List) {
          savedPermissions = permissions;
        }

        debugPrint('JWT permissions count: ${savedPermissions.length}');
        debugPrint('JWT permissions: $savedPermissions');
      }
    } catch (e) {
      debugPrint('JWT permission restoration failed: $e');
    }
  }

  runApp(
    AppProviders.create(
      apiProvider: apiProvider,
      apiService: apiService,
      savedPermissions: savedPermissions,
      child: MyApp(
        initialScreen: initialScreen,
      ),
    ),
  );

  AuthManager().initialize();
}