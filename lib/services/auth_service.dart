import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'api_service.dart';

/// AuthService - Handles user authentication with the Lohono backend.
///
/// Endpoints:
///   POST /v1/auth/register  → Register a new user
///   POST /v1/auth/login     → Login and get JWT token
///   GET  /v1/auth/profile   → Get current user profile
///
/// Token is stored in SharedPreferences for persistence across app restarts.
class AuthService {
  static const String _tokenKey = 'jwt_access_token';
  static const String _refreshTokenKey = 'jwt_refresh_token';
  static const String _userNameKey = 'user_name';
  static const String _userEmailKey = 'user_email';

  // ═══════════════════════════════════════════════════════════
  // Register
  // ═══════════════════════════════════════════════════════════
  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final uri = Uri.parse('${ApiService.baseUrl}/v1/auth/register');

    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'name': name, 'email': email, 'password': password}),
    );

    final body = jsonDecode(response.body);

    if (response.statusCode == 201 || response.statusCode == 200) {
      // Save tokens
      final data = body['data'] ?? body;
      await _saveAuthData(data);
      return data;
    } else {
      throw ApiException(
        response.statusCode,
        body['message'] ?? 'Registration failed',
      );
    }
  }

  // ═══════════════════════════════════════════════════════════
  // Login
  // ═══════════════════════════════════════════════════════════
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final uri = Uri.parse('${ApiService.baseUrl}/v1/auth/login');

    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    final body = jsonDecode(response.body);

    if (response.statusCode == 200) {
      // Save tokens
      final data = body['data'] ?? body;
      await _saveAuthData(data);
      return data;
    } else {
      throw ApiException(
        response.statusCode,
        body['message'] ?? 'Login failed',
      );
    }
  }

  // ═══════════════════════════════════════════════════════════
  // Token Management
  // ═══════════════════════════════════════════════════════════

  /// Get the stored JWT access token
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  /// Check if user is logged in (has a stored token)
  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  /// Get stored user name
  static Future<String?> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userNameKey);
  }

  /// Get stored user email
  static Future<String?> getUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userEmailKey);
  }

  /// Clear all auth data (logout)
  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_refreshTokenKey);
    await prefs.remove(_userNameKey);
    await prefs.remove(_userEmailKey);
  }

  /// Logout — clear tokens
  static Future<void> logout() async {
    await clearToken();
  }

  // ─── Private Helpers ────────────────────────────────────
  static Future<void> _saveAuthData(Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();

    print(
      '🔐 [AuthService] Raw login response data keys: ${data.keys.toList()}',
    );
    print('🔐 [AuthService] Full data: $data');

    // Backend returns: { user: {...}, tokens: { access_token, refresh_token } }
    final tokens = data['tokens'] as Map<String, dynamic>?;
    print('🔐 [AuthService] Tokens object: $tokens');

    if (tokens != null) {
      if (tokens['access_token'] != null) {
        await prefs.setString(_tokenKey, tokens['access_token']);
        print(
          '✅ [AuthService] Access token saved: ${tokens['access_token'].toString().substring(0, 20)}...',
        );
      } else {
        print('❌ [AuthService] access_token is null in tokens');
      }
      if (tokens['refresh_token'] != null) {
        await prefs.setString(_refreshTokenKey, tokens['refresh_token']);
        print('✅ [AuthService] Refresh token saved');
      }
    } else {
      print('❌ [AuthService] tokens object is null! Trying flat keys...');
      // Fallback: maybe tokens are at top level
      final possibleKeys = ['access_token', 'accessToken', 'token'];
      for (final key in possibleKeys) {
        if (data[key] != null) {
          await prefs.setString(_tokenKey, data[key]);
          print('✅ [AuthService] Found token at data["$key"]');
          break;
        }
      }
    }

    // Save user info if present
    final user = data['user'] as Map<String, dynamic>?;
    if (user != null) {
      if (user['name'] != null) {
        await prefs.setString(_userNameKey, user['name']);
      }
      if (user['email'] != null) {
        await prefs.setString(_userEmailKey, user['email']);
      }
    }

    // Verify save worked
    final savedToken = prefs.getString(_tokenKey);
    print(
      '🔐 [AuthService] Verification - saved token exists: ${savedToken != null && savedToken.isNotEmpty}',
    );
  }
}
