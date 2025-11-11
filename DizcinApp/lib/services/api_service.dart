import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = "http://192.168.1.41:5188/api";

  /// Ortak header oluşturma
  static Future<Map<String, String>> _headers({bool withAuth = true}) async {
    final headers = {"Content-Type": "application/json"};
    if (withAuth) {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token");
      if (token != null && token.isNotEmpty) {
        headers["Authorization"] = "Bearer $token";
      }
    }
    return headers;
  }

  /// GET isteği
  static Future<http.Response> get(
    String endpoint, {
    Map<String, String>? queryParams,
    bool withAuth = true,
  }) async {
    final headers = await _headers(withAuth: withAuth);
    final uri = Uri.parse(
      "$baseUrl/$endpoint",
    ).replace(queryParameters: queryParams);
    return http.get(uri, headers: headers);
  }

  /// POST isteği
  static Future<http.Response> post(
    String endpoint,
    Map<String, dynamic> body, {
    bool withAuth = true,
    bool saveToken = false, // login sonrası token kaydetmek için
  }) async {
    final headers = await _headers(withAuth: withAuth);
    final res = await http.post(
      Uri.parse("$baseUrl/$endpoint"),
      headers: headers,
      body: jsonEncode(body),
    );

    if (saveToken && res.statusCode == 200) {
      final data = jsonDecode(res.body);
      if (data["token"] != null) {
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString("token", data["token"]);
        if (data["id"] != null) await prefs.setInt("userId", data["id"]);
        if (data["username"] != null) {
          await prefs.setString("username", data["username"]);
        }
      }
    }

    return res;
  }

  /// PUT isteği
  static Future<http.Response> put(
    String endpoint,
    Map<String, dynamic> body, {
    bool withAuth = true,
  }) async {
    final headers = await _headers(withAuth: withAuth);
    return http.put(
      Uri.parse("$baseUrl/$endpoint"),
      headers: headers,
      body: jsonEncode(body),
    );
  }

  /// DELETE isteği
  static Future<http.Response> delete(
    String endpoint, {
    bool withAuth = true,
  }) async {
    final headers = await _headers(withAuth: withAuth);
    return http.delete(Uri.parse("$baseUrl/$endpoint"), headers: headers);
  }
}
