import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/villa.dart';
import '../models/quote.dart';
import '../models/search_params.dart';
import 'auth_service.dart';

/// ApiService - Real HTTP client for the Lohono backend.
///
/// Replaces MockDataService with actual API calls to:
///   - GET /v1/villas/availability  (API #1)
///   - GET /v1/villas/{id}/quote    (API #2)
///
/// Uses JWT token from AuthService for protected endpoints.
class ApiService {
  // ─── Base URL Configuration ─────────────────────────────
  // For Android emulator use: http://10.0.2.2:3000
  // For iOS simulator use:    http://localhost:3000
  // For Chrome/web use:       http://localhost:3000
  // For physical device use:  http://<your-ip>:3000
  static const String baseUrl = 'http://localhost:3000';

  /// Helper: build headers with JWT token
  static Future<Map<String, String>> _authHeaders() async {
    final token = await AuthService.getToken();
    print('🔑 [ApiService] Token from storage: ${token != null ? "${token.substring(0, 20)}..." : "NULL"}');
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // ═══════════════════════════════════════════════════════════
  // API #1: GET /v1/villas/availability
  // ═══════════════════════════════════════════════════════════
  /// Returns villas that are fully available for the given stay window.
  /// Maps SearchParams to API query parameters.
  static Future<Map<String, dynamic>> getAvailableVillas(
      SearchParams params) async {
    final queryParams = <String, String>{
      'sort': params.sort,
      'order': params.order,
      'page': params.page.toString(),
      'limit': params.limit.toString(),
    };

    // Only send dates if user actually selected them
    // Backend now supports browse mode without dates (PDF Sec 3.1)
    if (params.hasDates) {
      queryParams['check_in'] = _formatDate(params.checkIn!);
      queryParams['check_out'] = _formatDate(params.checkOut!);
    }

    // Add location filter
    if (params.destination.isNotEmpty) {
      queryParams['location'] = params.destination;
    }

    // Add guest filter
    if (params.guests != null) {
      queryParams['min_guests'] = params.guests.toString();
    }

    // Add bedroom filter
    if (params.minBedrooms != null) {
      queryParams['min_bedrooms'] = params.minBedrooms.toString();
    }

    // Add price range filters
    if (params.minPrice != null) {
      queryParams['min_price'] = params.minPrice.toString();
    }
    if (params.maxPrice != null) {
      queryParams['max_price'] = params.maxPrice.toString();
    }

    // Add tag filters (comma-separated)
    if (params.selectedTags.isNotEmpty) {
      queryParams['tags'] = params.selectedTags.join(',');
    }

    final uri = Uri.parse('$baseUrl/v1/villas/availability')
        .replace(queryParameters: queryParams);

    final headers = await _authHeaders();
    final response = await http.get(uri, headers: headers);

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);

      // Parse the response into Villa objects
      final meta = body['meta'] as Map<String, dynamic>;
      final dataList = body['data'] as List<dynamic>;

      final villas = dataList
          .map((json) => Villa.fromJson(json as Map<String, dynamic>))
          .toList();

      return {
        'meta': meta,
        'data': villas,
      };
    } else if (response.statusCode == 401) {
      // Token expired or invalid — trigger re-login
      await AuthService.clearToken();
      throw ApiException(401, 'Session expired. Please login again.');
    } else {
      final body = jsonDecode(response.body);
      throw ApiException(
        response.statusCode,
        body['message'] ?? 'Failed to load villas',
      );
    }
  }

  // ═══════════════════════════════════════════════════════════
  // API #2: GET /v1/villas/{villa_id}/quote
  // ═══════════════════════════════════════════════════════════
  /// Returns itemized pricing quote with GST for a specific villa.
  static Future<Quote> getQuote({
    required int villaId,
    required DateTime checkIn,
    required DateTime checkOut,
  }) async {
    final queryParams = {
      'check_in': _formatDate(checkIn),
      'check_out': _formatDate(checkOut),
    };

    final uri = Uri.parse('$baseUrl/v1/villas/$villaId/quote')
        .replace(queryParameters: queryParams);

    final headers = await _authHeaders();
    final response = await http.get(uri, headers: headers);

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      // The API returns { success: true, data: { ... } }
      // or directly the quote object — handle both
      final data = body['data'] ?? body;
      return Quote.fromJson(data as Map<String, dynamic>);
    } else if (response.statusCode == 401) {
      await AuthService.clearToken();
      throw ApiException(401, 'Session expired. Please login again.');
    } else if (response.statusCode == 404) {
      throw ApiException(404, 'Villa not found');
    } else {
      final body = jsonDecode(response.body);
      throw ApiException(
        response.statusCode,
        body['message'] ?? 'Failed to load quote',
      );
    }
  }

  // ─── Helpers ────────────────────────────────────────────
  static String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}

/// Custom exception for API errors
class ApiException implements Exception {
  final int statusCode;
  final String message;

  ApiException(this.statusCode, this.message);

  @override
  String toString() => 'ApiException($statusCode): $message';
}