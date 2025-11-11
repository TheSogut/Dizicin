import 'dart:convert';
import 'package:dizicin_new/screens/login_page.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

import '../services/api_service.dart'; // ApiService sınıfını buradan import et

/// Kullanıcı adı / e-posta uygunluk kontrolü sonucu
class AvailabilityResult {
  final bool isEmailAvailable;
  final bool isUsernameAvailable;

  AvailabilityResult({
    required this.isEmailAvailable,
    required this.isUsernameAvailable,
  });

  factory AvailabilityResult.fromJson(Map<String, dynamic> json) {
    return AvailabilityResult(
      isEmailAvailable: json['isEmailAvailable'] ?? true,
      isUsernameAvailable: json['isUsernameAvailable'] ?? true,
    );
  }
}

class AuthService {
  static const String _basePath = 'auth';

  /// Kullanıcı adı ve/veya e-posta uygunluk kontrolü
  static Future<AvailabilityResult> checkAvailability({
    String? email,
    String? username,
  }) async {
    final queryParams = <String, String>{};
    if (email != null) queryParams['email'] = email;
    if (username != null) queryParams['username'] = username;

    final res = await ApiService.get(
      '$_basePath/availability',
      queryParams: queryParams.isEmpty ? null : queryParams,
      withAuth: false,
    );

    if (res.statusCode == 200) {
      return AvailabilityResult.fromJson(jsonDecode(res.body));
    } else {
      throw Exception('Uygunluk kontrolü başarısız: ${res.statusCode}');
    }
  }

  /// Kullanıcı kayıt metodu
  static Future<bool> register({
    required String firstName,
    required String lastName,
    required String username,
    required String email,
    required String password,
    required DateTime birthDate,
    required String gender,
    String? profilePhotoBase64,
    String? coverPhotoBase64,
    String? biography,
  }) async {
    final body = {
      'firstName': firstName,
      'lastName': lastName,
      'username': username,
      'email': email,
      'birthDate': birthDate.toIso8601String(),
      'password': password,
      'gender': gender,
      'profilePhotoBase64': profilePhotoBase64,
      'coverPhotoBase64': coverPhotoBase64,
      'biography': biography,
    };

    final res = await ApiService.post(
      '$_basePath/register',
      body,
      withAuth: false,
    );

    return res.statusCode == 200;
  }

  /// Kullanıcı giriş metodu
  static Future<bool> login(String usernameOrEmail, String password) async {
    final body = {'usernameOrEmail': usernameOrEmail, 'password': password};

    final res = await ApiService.post(
      '$_basePath/login',
      body,
      withAuth: false,
      saveToken: true,
    );

    return res.statusCode == 200;
  }

  static Future<void> logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("token");
    await prefs.remove("userId");

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => LoginScreen()),
      (route) => false,
    );
  }

  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile', 'openid'],
    signInOption: SignInOption.standard,
  );

  /// Google ile giriş ve backend’e gönderim
  Future<http.Response?> signInWithGoogleAndSendToBackend() async {
    try {
      await _googleSignIn.signOut(); // önceki oturumu temizle
      final GoogleSignInAccount? account =
          await _googleSignIn.signIn(); // sonra yeni giriş
      if (account == null) {
        return null;
      }

      final GoogleSignInAuthentication auth = await account.authentication;
      final String? idToken = auth.idToken;

      if (idToken == null) {
        throw Exception('ID token null (config veya platform sorunu olabilir)');
      }

      final String name = account.displayName ?? "";
      final String email = account.email;

      final response = await ApiService.post(
        'auth/google-login',
        {'idToken': idToken, 'name': name, 'email': email},
        withAuth: false,
        saveToken: true,
      );

      return response;
    } catch (e) {
      debugPrint("Google login hatası: $e");
      rethrow;
    }
  }
}
