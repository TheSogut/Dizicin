import 'package:dizicin_new/services/api_service.dart';

class UserService {
  static const String baseUrl =
      "http://10.0.2.2:5000/api/user"; // senin API adresin
  static String? token; // login sonrası AuthService’den set edilmeli

  static Future<bool> updateProfile({
    required String username,
    required String email,
    String? biography,
    String? gender,
    String? profilePhotoBase64,
    String? coverPhotoBase64,
  }) async {
    final response = await ApiService.put(
      "user/update", // endpoint
      {
        "username": username,
        "email": email,
        "biography": biography,
        "gender": gender,
        "profilePhoto": profilePhotoBase64,
        "coverPhoto": coverPhotoBase64,
      },
      withAuth: true,
    );

    if (response.statusCode == 200) {
      return true;
    } else {
      print("Hata: ${response.statusCode} - ${response.body}");
      return false;
    }
  }
}
