import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:dizicin_new/screens/details_page.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';
import '../services/user_service.dart';

class GoogleProfileSetupPage extends StatefulWidget {
  final String email;

  const GoogleProfileSetupPage({super.key, required this.email});

  @override
  State<GoogleProfileSetupPage> createState() => _GoogleProfileSetupPageState();
}

class _GoogleProfileSetupPageState extends State<GoogleProfileSetupPage> {
  final _formKey = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _username = TextEditingController();
  final _bioController = TextEditingController();
  DateTime? _birthDate;
  String? _gender; // artık null olabilir
  File? profileImage;
  File? coverImage;
  bool _checkingUsername = false;
  bool _isUsernameAvailable = true;
  Timer? _debounceUser;
  String _lastUsernameQueried = '';
  bool _loading = false;

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _username.dispose();
    _bioController.dispose();
    _debounceUser?.cancel();
    super.dispose();
  }

  Future<void> _checkUsername(String value) async {
    _debounceUser?.cancel();
    _debounceUser = Timer(const Duration(milliseconds: 400), () async {
      final v = value.trim();
      if (v.isEmpty || v.length < 3) {
        setState(() {
          _isUsernameAvailable = true;
          _checkingUsername = false;
        });
        return;
      }
      setState(() => _checkingUsername = true);
      _lastUsernameQueried = v;
      try {
        final res = await AuthService.checkAvailability(username: v);
        if (!mounted || _lastUsernameQueried != v) return;
        setState(() => _isUsernameAvailable = res.isUsernameAvailable);
      } catch (_) {
        if (!mounted) return;
        setState(() => _isUsernameAvailable = true);
      } finally {
        if (mounted) setState(() => _checkingUsername = false);
      }
    });
  }

  Future<void> _pickImage(bool isProfile) async {
    final pickedFile = await ImagePicker().pickImage(
      source: ImageSource.gallery,
    );
    if (pickedFile != null) {
      setState(() {
        if (isProfile) {
          profileImage = File(pickedFile.path);
        } else {
          coverImage = File(pickedFile.path);
        }
      });
    }
  }

  Future<String?> _compressAndBase64(File? file) async {
    if (file == null) return null;
    final result = await FlutterImageCompress.compressWithFile(
      file.absolute.path,
      minWidth: 800,
      quality: 60,
      format: CompressFormat.jpeg,
    );
    if (result == null) return null;
    return base64Encode(result);
  }

  bool _olderThan7(DateTime d) {
    final now = DateTime.now();
    final hadBirthday =
        (now.month > d.month) || (now.month == d.month && now.day >= d.day);
    final age = now.year - d.year - (hadBirthday ? 0 : 1);
    return age > 7;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_birthDate == null || !_olderThan7(_birthDate!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Geçerli doğum tarihi girin')),
      );
      return;
    }
    if (_gender == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Cinsiyet seçin')));
      return;
    }

    setState(() => _loading = true);
    try {
      final profileB64 = await _compressAndBase64(profileImage);
      final coverB64 = await _compressAndBase64(coverImage);
      final bio =
          _bioController.text.trim().isEmpty
              ? null
              : _bioController.text.trim();

      final ok = await AuthService.register(
        firstName: _firstName.text.trim(),
        lastName: _lastName.text.trim(),
        username: _username.text.trim(),
        email: widget.email,
        password: "", // Google login'de boş
        birthDate: _birthDate!,
        gender: _gender!,
        profilePhotoBase64: profileB64,
        coverPhotoBase64: coverB64,
        biography: bio,
      );

      if (ok) {
        final loginRes = await ApiService.post(
          "auth/google-login",
          {
            "email": widget.email,
            "name": "${_firstName.text.trim()} ${_lastName.text.trim()}",
          },
          withAuth: false,
          saveToken: true,
        );

        if (loginRes.statusCode == 200) {
          final data = jsonDecode(loginRes.body);
          final int userId = data["id"];
          final String username = data["username"];
          final String token = data["token"];
          UserService.token = token;

          SharedPreferences prefs = await SharedPreferences.getInstance();
          await prefs.setInt("userId", userId);
          await prefs.setString("username", username);
          await prefs.setString("token", token);

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => CustomBottomNavExample()),
          );
        }
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Kayıt başarısız')));
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Hata: $e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        GestureDetector(
                          onTap: () => _pickImage(false),
                          child: Container(
                            height: 150,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.grey[800],
                              image:
                                  coverImage != null
                                      ? DecorationImage(
                                        image: FileImage(coverImage!),
                                        fit: BoxFit.cover,
                                      )
                                      : null,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.add_a_photo,
                                color: Colors.white,
                                size: 40,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: -40,
                          left: 16,
                          child: GestureDetector(
                            onTap: () => _pickImage(true),
                            child: CircleAvatar(
                              radius: 50,
                              backgroundColor: Colors.white,
                              child: CircleAvatar(
                                radius: 48,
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
                    const SizedBox(height: 60), // profil foto taşma için boşluk
                    _buildText(
                      _firstName,
                      'Ad',
                      (v) => v!.trim().isEmpty ? 'Zorunlu' : null,
                    ),
                    _buildText(
                      _lastName,
                      'Soyad',
                      (v) => v!.trim().isEmpty ? 'Zorunlu' : null,
                    ),
                    TextFormField(
                      controller: _username,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: 'Kullanıcı adı',
                        labelStyle: const TextStyle(color: Colors.white70),
                        suffixIcon:
                            _checkingUsername
                                ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: Padding(
                                    padding: EdgeInsets.all(8.0),
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  ),
                                )
                                : Icon(
                                  _isUsernameAvailable
                                      ? Icons.check
                                      : Icons.error,
                                  color:
                                      _isUsernameAvailable
                                          ? Colors.green
                                          : Colors.red,
                                ),
                        enabledBorder: const OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.white24),
                        ),
                        focusedBorder: const OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.white70),
                        ),
                      ),
                      onChanged: _checkUsername,
                      validator: (v) {
                        final val = v!.trim();
                        if (val.isEmpty) return 'Zorunlu';
                        if (val.length < 3) return 'En az 3 karakter';
                        if (!_isUsernameAvailable)
                          return 'Bu kullanıcı adı kullanılıyor';
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        _birthDate == null
                            ? 'Doğum tarihi seç'
                            : DateFormat('dd.MM.yyyy').format(_birthDate!),
                        style: const TextStyle(color: Colors.white),
                      ),
                      trailing: const Icon(
                        Icons.calendar_today,
                        color: Colors.white70,
                      ),
                      onTap: () async {
                        final now = DateTime.now();
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: DateTime(now.year - 18),
                          firstDate: DateTime(now.year - 120),
                          lastDate: now,
                          helpText: 'Doğum tarihi',
                          builder:
                              (context, child) =>
                                  Theme(data: ThemeData.dark(), child: child!),
                        );
                        if (picked != null) setState(() => _birthDate = picked);
                      },
                    ),
                    if (_birthDate != null && !_olderThan7(_birthDate!))
                      const Text(
                        'Kullanıcı 7 yaşından büyük olmalı',
                        style: TextStyle(color: Colors.red),
                      ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _gender,
                      items: const [
                        DropdownMenuItem(value: 'Male', child: Text('Erkek')),
                        DropdownMenuItem(value: 'Female', child: Text('Kadın')),
                        DropdownMenuItem(value: 'Other', child: Text('Diğer')),
                      ],
                      onChanged: (v) => setState(() => _gender = v),
                      dropdownColor: Colors.black,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: 'Cinsiyet',
                        labelStyle: TextStyle(color: Colors.white70),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.white24),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.white70),
                        ),
                      ),
                      validator: (v) => v == null ? 'Zorunlu' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _bioController,
                      maxLength: 200,
                      maxLines: 3,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText:
                            "Biyografinizi yazın (opsiyonel, max 200 karakter)",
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
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _loading ? null : _submit,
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
                  ],
                ),
              ),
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

  Widget _buildText(
    TextEditingController c,
    String label,
    String? Function(String?) validator,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: c,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white70),
          enabledBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Colors.white24),
          ),
          focusedBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Colors.white70),
          ),
        ),
        validator: validator,
      ),
    );
  }
}
