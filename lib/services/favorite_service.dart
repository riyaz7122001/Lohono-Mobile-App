import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/villa.dart';
import 'api_service.dart';
import 'auth_service.dart';

/// FavoriteService — Handles villa wishlist/favorites.
///
/// Endpoints:
///   POST /v1/favorites/:villa_id  → Toggle favorite on/off
///   GET  /v1/favorites/ids        → Get favorited villa IDs (for heart state)
///   GET  /v1/favorites            → Get full favorited villa list
class FavoriteService {
  /// Toggle favorite for a villa. Returns true if now favorited, false if removed.
  static Future<bool> toggleFavorite(int villaId) async {
    final uri = Uri.parse('${ApiService.baseUrl}/v1/favorites/$villaId');
    final headers = await _authHeaders();

    final response = await http.post(uri, headers: headers);

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return body['data']['favorited'] as bool;
    } else if (response.statusCode == 401) {
      await AuthService.clearToken();
      throw ApiException(401, 'Session expired. Please login again.');
    } else {
      final body = jsonDecode(response.body);
      throw ApiException(
        response.statusCode,
        body['message'] ?? 'Failed to toggle favorite',
      );
    }
  }

  /// Get the set of villa IDs the user has favorited (lightweight).
  /// Used on listing screen load to set heart icon states.
  static Future<Set<int>> getFavoriteIds() async {
    final uri = Uri.parse('${ApiService.baseUrl}/v1/favorites/ids');
    final headers = await _authHeaders();

    final response = await http.get(uri, headers: headers);

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      final ids = (body['data'] as List<dynamic>).cast<int>();
      return ids.toSet();
    } else if (response.statusCode == 401) {
      await AuthService.clearToken();
      throw ApiException(401, 'Session expired. Please login again.');
    } else {
      return <int>{}; // Return empty on error
    }
  }

  /// Get full list of favorited villas with details (for favorites screen).
  static Future<List<Villa>> getFavoriteVillas() async {
    final uri = Uri.parse('${ApiService.baseUrl}/v1/favorites');
    final headers = await _authHeaders();

    final response = await http.get(uri, headers: headers);

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      final dataList = body['data'] as List<dynamic>;
      return dataList
          .map((json) => Villa.fromJson(json as Map<String, dynamic>))
          .toList();
    } else if (response.statusCode == 401) {
      await AuthService.clearToken();
      throw ApiException(401, 'Session expired. Please login again.');
    } else {
      throw ApiException(response.statusCode, 'Failed to load favorites');
    }
  }

  static Future<Map<String, String>> _authHeaders() async {
    final token = await AuthService.getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }
}