
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

class ApiService {
  // Chrome menggunakan localhost, HP menggunakan IP laptop.
  static const String baseUrl = kIsWeb
      ? 'http://localhost:3000'
      : 'http://192.168.2.111:3000';

  static Future<Map<String, dynamic>> _request({
    required String method,
    required String endpoint,
    Map<String, dynamic>? body,
  }) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('Pengguna belum login.');
    }

    final token = await user.getIdToken();
    final uri = Uri.parse('$baseUrl$endpoint');

    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };

    late http.Response response;

    switch (method) {
      case 'GET':
        response = await http.get(uri, headers: headers);
        break;

      case 'POST':
        response = await http.post(
          uri,
          headers: headers,
          body: jsonEncode(body),
        );
        break;

      case 'PATCH':
        response = await http.patch(
          uri,
          headers: headers,
          body: jsonEncode(body),
        );
        break;

      case 'DELETE':
        response = await http.delete(uri, headers: headers);
        break;

      default:
        throw Exception('Metode API tidak dikenal.');
    }

    final Map<String, dynamic> result =
        jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        result['message'] ?? 'Terjadi kesalahan pada server.',
      );
    }

    return result;
  }

  // =========================
  // PROFIL PENGGUNA
  // =========================

  static Future<Map<String, dynamic>> createProfile(
    Map<String, dynamic> profile,
  ) async {
    return _request(
      method: 'POST',
      endpoint: '/api/users/profile',
      body: profile,
    );
  }

  static Future<Map<String, dynamic>> getProfile() async {
    return _request(
      method: 'GET',
      endpoint: '/api/users/profile',
    );
  }

  static Future<Map<String, dynamic>> updateProfile(
    Map<String, dynamic> profile,
  ) async {
    return _request(
      method: 'PATCH',
      endpoint: '/api/users/profile',
      body: profile,
    );
  }

  // =========================
  // CATATAN MAKANAN
  // =========================

  static Future<Map<String, dynamic>> getFoodLogs() async {
    return _request(
      method: 'GET',
      endpoint: '/api/food-logs',
    );
  }

  static Future<Map<String, dynamic>> createFoodLog(
    Map<String, dynamic> food,
  ) async {
    return _request(
      method: 'POST',
      endpoint: '/api/food-logs',
      body: food,
    );
  }

  static Future<Map<String, dynamic>> updateFoodLog(
    String logId,
    Map<String, dynamic> food,
  ) async {
    return _request(
      method: 'PATCH',
      endpoint: '/api/food-logs/$logId',
      body: food,
    );
  }

  static Future<Map<String, dynamic>> deleteFoodLog(
    String logId,
  ) async {
    return _request(
      method: 'DELETE',
      endpoint: '/api/food-logs/$logId',
    );
  }

  // =========================
  // CATATAN AIR MINUM
  // =========================

  static Future<Map<String, dynamic>> getWaterLogs() async {
    return _request(
      method: 'GET',
      endpoint: '/api/water-logs',
    );
  }

  static Future<Map<String, dynamic>> createWaterLog(
    Map<String, dynamic> water,
  ) async {
    return _request(
      method: 'POST',
      endpoint: '/api/water-logs',
      body: water,
    );
  }

  static Future<Map<String, dynamic>> updateWaterLog(
    String waterLogId,
    Map<String, dynamic> water,
  ) async {
    return _request(
      method: 'PATCH',
      endpoint: '/api/water-logs/$waterLogId',
      body: water,
    );
  }

  static Future<Map<String, dynamic>> deleteWaterLog(
    String waterLogId,
  ) async {
    return _request(
      method: 'DELETE',
      endpoint: '/api/water-logs/$waterLogId',
    );
  }

  // =========================
  // RIWAYAT BERAT BADAN
  // =========================

  static Future<Map<String, dynamic>> getWeightHistory() async {
    return _request(
      method: 'GET',
      endpoint: '/api/weight-history',
    );
  }

  static Future<Map<String, dynamic>> createWeightHistory(
    Map<String, dynamic> weight,
  ) async {
    return _request(
      method: 'POST',
      endpoint: '/api/weight-history',
      body: weight,
    );
  }

  static Future<Map<String, dynamic>> updateWeightHistory(
    String weightId,
    Map<String, dynamic> weight,
  ) async {
    return _request(
      method: 'PATCH',
      endpoint: '/api/weight-history/$weightId',
      body: weight,
    );
  }

  static Future<Map<String, dynamic>> deleteWeightHistory(
    String weightId,
  ) async {
    return _request(
      method: 'DELETE',
      endpoint: '/api/weight-history/$weightId',
    );
  }
}
