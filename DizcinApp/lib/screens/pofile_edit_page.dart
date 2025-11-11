import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import '../models/user_profile.dart';
import '../services/user_service.dart';

class ProfileEditPage extends StatefulWidget {
  final UserProfile profile;

  const ProfileEditPage({super.key, required this.profile});

  @override
  State<ProfileEditPage> createState() => _ProfileEditPageState();
}

class _ProfileEditPageState extends State<ProfileEditPage> {
  File? coverImage;
  File? profileImage;
  late TextEditingController usernameController;
  late TextEditingController emailController;
  late TextEditingController bioController;
  String? selectedGender;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    usernameController = TextEditingController(text: widget.profile.username);
    emailController = TextEditingController(text: widget.profile.email);
    bioController = TextEditingController(text: widget.profile.biography ?? "");
    selectedGender = widget.profile.gender;
  }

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

  Future<void> _saveChanges() async {
    setState(() => _loading = true);
    try {
      final profileB64 =
          await _compressAndBase64(profileImage) ?? widget.profile.profilePhoto;
      final coverB64 =
          await _compressAndBase64(coverImage) ?? widget.profile.coverPhoto;

      final ok = await UserService.updateProfile(
        username: usernameController.text.trim(),
        email: emailController.text.trim(),
        biography: bioController.text.trim(),
        gender: selectedGender,
        profilePhotoBase64: profileB64,
        coverPhotoBase64: coverB64,
      );

      if (ok) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Değişiklikler kaydedildi')),
        );
        Navigator.pop(context, true); // geri dön ve profili yenile
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Kayıt başarısız. Kullanıcı adı veya e-posta alınmış olabilir.',
            ),
          ),
        );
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

  @override
  Widget build(BuildContext context) {
    final profileImageProvider =
        profileImage != null
            ? FileImage(profileImage!)
            : (widget.profile.profilePhoto != null &&
                    widget.profile.profilePhoto!.isNotEmpty
                ? MemoryImage(base64Decode(widget.profile.profilePhoto!))
                    as ImageProvider
                : null);

    final coverImageProvider =
        coverImage != null
            ? FileImage(coverImage!)
            : (widget.profile.coverPhoto != null &&
                    widget.profile.coverPhoto!.isNotEmpty
                ? MemoryImage(base64Decode(widget.profile.coverPhoto!))
                    as ImageProvider
                : null);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              children: [
                // Cover + Profile foto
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
                            // ✅ Arka plan fotoğraf
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.grey[800],
                                image:
                                    coverImageProvider != null
                                        ? DecorationImage(
                                          image: coverImageProvider,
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
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.3),
                                borderRadius: const BorderRadius.only(
                                  bottomLeft: Radius.circular(16),
                                  bottomRight: Radius.circular(16),
                                ),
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
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              // ✅ Profil fotoğrafı
                              CircleAvatar(
                                radius: 59,
                                backgroundImage: profileImageProvider,
                              ),

                              // ✅ Grimsi overlay
                              Container(
                                width: 118, // 2 * radius (59*2)
                                height: 118,
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.3),
                                  shape: BoxShape.circle,
                                ),
                              ),

                              // ✅ Ortadaki ikon
                              const Icon(
                                Icons.add_a_photo,
                                color: Colors.white,
                                size: 28,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 80),

                // Username
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: TextField(
                    controller: usernameController,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      labelText: "Kullanıcı Adı",
                      labelStyle: TextStyle(color: Colors.white70),
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Email
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: TextField(
                    controller: emailController,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      labelText: "E-posta",
                      labelStyle: TextStyle(color: Colors.white70),
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Bio
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: TextField(
                    controller: bioController,
                    maxLength: 200,
                    maxLines: 3,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: "Biyografi",
                      labelStyle: const TextStyle(color: Colors.white70),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      counterStyle: const TextStyle(color: Colors.white70),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Gender
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: DropdownButtonFormField<String>(
                    value: selectedGender,
                    items: const [
                      DropdownMenuItem(value: "Male", child: Text("Erkek")),
                      DropdownMenuItem(value: "Female", child: Text("Kadın")),
                      DropdownMenuItem(value: "Other", child: Text("Diğer")),
                    ],
                    onChanged: (val) => setState(() => selectedGender = val),
                    decoration: const InputDecoration(
                      labelText: "Cinsiyet",
                      labelStyle: TextStyle(color: Colors.white70),
                      border: OutlineInputBorder(),
                    ),
                    dropdownColor: Colors.grey[900],
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                const SizedBox(height: 30),

                // Save button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _loading ? null : _saveChanges,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF7A0C0C),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        "DEĞİŞİKLİKLERİ KAYDET",
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.white,
                          fontFamily: 'Oswald',
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 40),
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
