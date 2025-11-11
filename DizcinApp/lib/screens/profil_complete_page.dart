import 'dart:convert';
import 'dart:io';
import 'package:dizicin_new/screens/details_page.dart';
import 'package:dizicin_new/services/api_service.dart';
import 'package:dizicin_new/services/user_service.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/auth_service.dart';

class ProfileCompletePage extends StatefulWidget {
  final String firstName;
  final String lastName;
  final String username;
  final String email;
  final String password;
  final DateTime birthDate;
  final String gender;

  const ProfileCompletePage({
    super.key,
    required this.firstName,
    required this.lastName,
    required this.username,
    required this.email,
    required this.password,
    required this.birthDate,
    required this.gender,
  });

  @override
  State<ProfileCompletePage> createState() => _ProfileCompletePageState();
}

class _ProfileCompletePageState extends State<ProfileCompletePage> {
  File? coverImage;
  File? profileImage;
  final TextEditingController bioController = TextEditingController();
  bool _loading = false;

  Future<void> pickCoverImage() async {
    final pickedFile = await ImagePicker().pickImage(
      source: ImageSource.gallery,
    );
    if (pickedFile != null) setState(() => coverImage = File(pickedFile.path));
  }

  Future<void> pickProfileImage() async {
    final pickedFile = await ImagePicker().pickImage(
      source: ImageSource.gallery,
    );
    if (pickedFile != null)
      setState(() => profileImage = File(pickedFile.path));
  }

  Future<String?> _compressAndBase64(
    File? file, {
    int quality = 60,
    int minWidth = 800,
  }) async {
    if (file == null) return null;
    final result = await FlutterImageCompress.compressWithFile(
      file.absolute.path,
      minWidth: minWidth,
      quality: quality,
      format: CompressFormat.jpeg,
    );
    if (result == null) return null;
    return base64Encode(result);
  }

  Future<void> _submit({bool skip = false}) async {
    setState(() => _loading = true);
    try {
      final bio =
          skip
              ? null
              : bioController.text.trim().isEmpty
              ? null
              : bioController.text.trim();
      final profileB64 = skip ? null : await _compressAndBase64(profileImage);
      final coverB64 = skip ? null : await _compressAndBase64(coverImage);

      final ok = await AuthService.register(
        firstName: widget.firstName,
        lastName: widget.lastName,
        username: widget.username,
        email: widget.email,
        password: widget.password,
        birthDate: widget.birthDate,
        gender: widget.gender,
        profilePhotoBase64: profileB64,
        coverPhotoBase64: coverB64,
        biography: bio,
      );

      if (ok) {
        if (!mounted) return;
        final loggedIn = await _login(
          userName: widget.username,
          password: widget.password,
        );
        if (loggedIn) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const CustomBottomNavExample()),
            (route) => false,
          );
        }
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Kayıt başarısız')));
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Hata: $e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<bool> _login({
    required String userName,
    required String password,
  }) async {
    try {
      final response = await ApiService.post(
        "auth/login",
        {"username": userName, "password": password},
        withAuth: false, // girişte token gönderme
        saveToken: true, // gelen token'ı SharedPreferences'e kaydet
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // Backend cevabında id, username ve token alanlarının geldiğini varsayıyoruz
        final int userId = data["id"];
        final String username = data["username"];
        final String token = data["token"];
        UserService.token = token;

        // SharedPreferences’e kaydet
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setInt("userId", userId);
        await prefs.setString("username", username);
        await prefs.setString("token", token);

        return true; // Giriş başarılı
      } else if (response.statusCode == 401) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Kullanıcı adı veya şifre hatalı")),
        );
        return false;
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Giriş başarısız: ${response.body}")),
        );
        return false;
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Bağlantı hatası: $e")));
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    GestureDetector(
                      onTap: pickCoverImage,
                      child: Container(
                        height: 150,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: const BorderRadius.only(
                            bottomLeft: Radius.circular(16),
                            bottomRight: Radius.circular(16),
                          ),
                        ),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            // ✅ Cover fotoğraf (veya boş gri arka plan)
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.grey[800],
                                image:
                                    coverImage != null
                                        ? DecorationImage(
                                          image: FileImage(coverImage!),
                                          fit: BoxFit.cover,
                                        )
                                        : null,
                                borderRadius: const BorderRadius.only(
                                  bottomLeft: Radius.circular(16),
                                  bottomRight: Radius.circular(16),
                                ),
                              ),
                            ),

                            // ✅ Grimsi overlay (fotoğraf varsa üstüne biner)
                            Container(
                              decoration: const BoxDecoration(
                                borderRadius: BorderRadius.only(
                                  bottomLeft: Radius.circular(16),
                                  bottomRight: Radius.circular(16),
                                ),
                              ),
                              child: Container(
                                color: Colors.black.withOpacity(0.3),
                              ),
                            ),

                            // ✅ Ortadaki ikon
                            const Center(
                              child: Icon(
                                Icons.add_a_photo,
                                color: Colors.white,
                                size: 40,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    Positioned(
                      top: 16,
                      left: 16,
                      child: IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                    Positioned(
                      bottom: -40,
                      left: 40,
                      child: GestureDetector(
                        onTap: pickProfileImage,
                        child: CircleAvatar(
                          radius: 60,
                          backgroundColor: Colors.white,
                          child: CircleAvatar(
                            radius: 59,
                            backgroundImage:
                                profileImage != null
                                    ? FileImage(profileImage!)
                                    : null,
                            child:
                                profileImage == null
                                    ? const Icon(
                                      Icons.person,
                                      size: 40,
                                      color: Colors.black,
                                    )
                                    : null,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 80),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: TextField(
                    controller: bioController,
                    maxLength: 200,
                    maxLines: 3,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: "Biyografinizi yazın (max 200 karakter)",
                      hintStyle: const TextStyle(color: Colors.grey),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Colors.white70),
                      ),
                      filled: true,
                      fillColor: Colors.transparent,
                      counterStyle: const TextStyle(color: Colors.white70),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _loading ? null : () => _submit(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF7A0C0C),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        "TAMAMLA",
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.white,
                          fontFamily: 'Oswald',
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                TextButton(
                  onPressed: _loading ? null : () => _submit(skip: true),
                  child: const Text(
                    "ŞİMDİLİK ATLA",
                    style: TextStyle(color: Colors.white, fontFamily: 'Oswald'),
                  ),
                ),
              ],
            ),
          ),
          if (_loading)
            Container(
              color: Colors.black54,
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }
}
