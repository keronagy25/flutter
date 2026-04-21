import 'package:dio/dio.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import '../models/user_model.dart';
import 'local_storage_service.dart';

/// Authentication using JSONPlaceholder API + local storage
/// In real app replace base URL with your backend
class AuthService {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'https://jsonplaceholder.typicode.com',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {'Content-Type': 'application/json'},
    ),
  );

  // ═══════════════════════════════════════
  // REGISTER
  // ═══════════════════════════════════════
  Future<AuthResult> register({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      // Call API - POST /users (JSONPlaceholder)
      final response = await _dio.post(
        '/users',
        data: {
          'name': displayName,
          'email': email,
          'username': email.split('@').first,
          'password': _hashPassword(password),
        },
      );

      if (response.statusCode == 201) {
        // API returned success
        final data = response.data;

        // Create user model from response
        final user = UserModel(
          uid: data['id'].toString(),
          email: email,
          displayName: displayName,
          tripsCount: 0,
          createdAt: DateTime.now(),
        );

        // Generate token
        final token = _generateToken(user.uid, email);

        // ✅ Save to LOCAL STORAGE
        await LocalStorageService.saveToken(token);
        await LocalStorageService.saveUser(user);

        return AuthResult(success: true, user: user, token: token);
      }

      return AuthResult(
        success: false,
        error: 'Registration failed. Try again.',
      );
    } on DioException catch (e) {
      return AuthResult(
        success: false,
        error: _handleDioError(e),
      );
    } catch (e) {
      return AuthResult(success: false, error: e.toString());
    }
  }

  // ═══════════════════════════════════════
  // LOGIN
  // ═══════════════════════════════════════
  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    try {
      // Call API - GET /users (JSONPlaceholder)
      final response = await _dio.get('/users');

      if (response.statusCode == 200) {
        final users = response.data as List;

        // Find user by email (simulate check)
        final matchedUser = users.firstWhere(
          (u) => u['email'].toString().toLowerCase() ==
              email.toLowerCase(),
          orElse: () => null,
        );

        if (matchedUser != null) {
          // User found in API
          final user = UserModel(
            uid: matchedUser['id'].toString(),
            email: email,
            displayName: matchedUser['name'] ?? email.split('@').first,
            tripsCount: 0,
            createdAt: DateTime.now(),
          );

          final token = _generateToken(user.uid, email);

          // ✅ Save to LOCAL STORAGE
          await LocalStorageService.saveToken(token);
          await LocalStorageService.saveUser(user);

          return AuthResult(success: true, user: user, token: token);
        } else {
          // New user - create session locally
          final user = UserModel(
            uid: DateTime.now().millisecondsSinceEpoch.toString(),
            email: email,
            displayName: email.split('@').first,
            tripsCount: 0,
            createdAt: DateTime.now(),
          );

          final token = _generateToken(user.uid, email);

          // ✅ Save to LOCAL STORAGE
          await LocalStorageService.saveToken(token);
          await LocalStorageService.saveUser(user);

          return AuthResult(success: true, user: user, token: token);
        }
      }

      return AuthResult(
        success: false,
        error: 'Login failed. Please try again.',
      );
    } on DioException catch (e) {
      // ✅ Offline fallback - check local storage
      final savedUser = await LocalStorageService.getUser();
      final savedToken = await LocalStorageService.getToken();

      if (savedUser != null &&
          savedToken != null &&
          savedUser.email == email) {
        print('✅ Offline login from local storage');
        return AuthResult(
          success: true,
          user: savedUser,
          token: savedToken,
        );
      }

      return AuthResult(
        success: false,
        error: _handleDioError(e),
      );
    }
  }

  // ═══════════════════════════════════════
  // AUTO LOGIN (from saved token)
  // ═══════════════════════════════════════
  Future<AuthResult> autoLogin() async {
    final token = await LocalStorageService.getToken();
    final user = await LocalStorageService.getUser();

    if (token != null && user != null) {
      print('✅ Auto login successful from local storage');
      return AuthResult(success: true, user: user, token: token);
    }

    return AuthResult(success: false, error: 'No saved session');
  }

  // ═══════════════════════════════════════
  // LOGOUT
  // ═══════════════════════════════════════
  Future<void> logout() async {
    await LocalStorageService.clearAll();
    print('✅ Logged out and cleared local storage');
  }

  // ═══════════════════════════════════════
  // HELPERS
  // ═══════════════════════════════════════

  /// Hash password using SHA256
  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final hash = sha256.convert(bytes);
    return hash.toString();
  }

  /// Generate a simple token
  String _generateToken(String uid, String email) {
    final data = '$uid:$email:${DateTime.now().millisecondsSinceEpoch}';
    final bytes = utf8.encode(data);
    final hash = sha256.convert(bytes);
    return hash.toString();
  }

  String _handleDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Connection timeout. Check your internet.';
      case DioExceptionType.connectionError:
        return 'No internet connection.';
      default:
        return e.message ?? 'Something went wrong.';
    }
  }
}

// ─── Result Model ─────────────────────
class AuthResult {
  final bool success;
  final UserModel? user;
  final String? token;
  final String? error;

  AuthResult({
    required this.success,
    this.user,
    this.token,
    this.error,
  });
}