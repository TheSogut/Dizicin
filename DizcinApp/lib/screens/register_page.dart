import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/auth_service.dart';
import 'profil_complete_page.dart';

class RegisterStepOnePage extends StatefulWidget {
  const RegisterStepOnePage({super.key});

  @override
  State<RegisterStepOnePage> createState() => _RegisterStepOnePageState();
}

class _RegisterStepOnePageState extends State<RegisterStepOnePage> {
  final _formKey = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _username = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  DateTime? _birthDate;
  String _gender = 'Male';

  bool _checkingUsername = false;
  bool _checkingEmail = false;
  bool _isUsernameAvailable = true;
  bool _isEmailAvailable = true;

  Timer? _debounceUser;
  Timer? _debounceEmail;

  // Hangi değer için son kez kontrol yaptığımızı takip edelim (yarım kalan isteklerden gelen gecikmiş yanıtların UI'ı bozmasını önler)
  String _lastUsernameQueried = '';
  String _lastEmailQueried = '';

  final _emailReg = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  bool _validPassword(String p) =>
      RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d).{8,}$').hasMatch(p);

  bool _olderThan7(DateTime d) {
    final now = DateTime.now();
    final hadBirthday =
        (now.month > d.month) || (now.month == d.month && now.day >= d.day);
    final age = now.year - d.year - (hadBirthday ? 0 : 1);
    return age > 7;
  }

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _username.dispose();
    _email.dispose();
    _password.dispose();
    _debounceUser?.cancel();
    _debounceEmail?.cancel();
    super.dispose();
  }

  Future<void> _checkUsername(String value) async {
    _debounceUser?.cancel();
    _debounceUser = Timer(const Duration(milliseconds: 400), () async {
      final v = value.trim();
      if (v.isEmpty || v.length < 3) {
        // 3 karakterden kısa ise API'ye gitme, UI'ı neutral/uygun gör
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
        // Yanıt, son sorduğumuz değer için mi? (gelen geç yanıtları filtrele)
        if (!mounted || _lastUsernameQueried != v) return;
        setState(() => _isUsernameAvailable = res.isUsernameAvailable);
      } catch (_) {
        // Ağ hatasında optimistik davranma: kullanıcı bilgilensin
        if (!mounted) return;
        setState(() => _isUsernameAvailable = true);
      } finally {
        if (mounted) setState(() => _checkingUsername = false);
      }
    });
  }

  Future<void> _checkEmail(String value) async {
    _debounceEmail?.cancel();
    _debounceEmail = Timer(const Duration(milliseconds: 400), () async {
      final v = value.trim();
      if (v.isEmpty || !_emailReg.hasMatch(v)) {
        setState(() {
          _isEmailAvailable = true;
          _checkingEmail = false;
        });
        return;
      }
      setState(() => _checkingEmail = true);
      _lastEmailQueried = v;
      try {
        final res = await AuthService.checkAvailability(email: v);
        if (!mounted || _lastEmailQueried != v) return;
        setState(() => _isEmailAvailable = res.isEmailAvailable);
      } catch (_) {
        if (!mounted) return;
        setState(() => _isEmailAvailable = true);
      } finally {
        if (mounted) setState(() => _checkingEmail = false);
      }
    });
  }

  Future<void> _goNext() async {
    // Form valid mi?
    if (!_formKey.currentState!.validate()) return;

    // Doğum tarihi kontrolü
    if (_birthDate == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Doğum tarihi seçin')));
      return;
    }
    if (!_olderThan7(_birthDate!)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('7+ yaş şartı sağlanmalı')));
      return;
    }

    // Son kez backend’e sor (yarış durumlarını engelle)
    final u = _username.text.trim();
    final e = _email.text.trim();

    try {
      final res = await AuthService.checkAvailability(email: e, username: u);

      if (!res.isUsernameAvailable) {
        setState(
          () => _isUsernameAvailable = false,
        ); // ikon anında kırmızı olsun
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Bu kullanıcı adı zaten alınmış')),
        );
        return;
      }
      if (!res.isEmailAvailable) {
        setState(() => _isEmailAvailable = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Bu e‑posta zaten kayıtlı')),
        );
        return;
      }
    } catch (err) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Bağlantı hatası: $err')));
      return;
    }

    // Her şey temiz → ikinci sayfaya geç
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (_) => ProfileCompletePage(
              firstName: _firstName.text.trim(),
              lastName: _lastName.text.trim(),
              username: u,
              email: e,
              password: _password.text,
              birthDate: _birthDate!,
              gender: _gender,
            ),
      ),
    );
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 18, now.month, now.day),
      firstDate: DateTime(now.year - 120),
      lastDate: now,
      helpText: 'Doğum tarihi',
      builder: (context, child) => Theme(data: ThemeData.dark(), child: child!),
    );
    if (picked != null) setState(() => _birthDate = picked);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text('Kayıt', style: TextStyle(color: Colors.white)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: ListView(
            children: [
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

              // Kullanıcı adı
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
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          )
                          : Icon(
                            _isUsernameAvailable ? Icons.check : Icons.error,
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

              // E‑posta
              TextFormField(
                controller: _email,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'E‑posta',
                  labelStyle: const TextStyle(color: Colors.white70),
                  suffixIcon:
                      _checkingEmail
                          ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: Padding(
                              padding: EdgeInsets.all(8.0),
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          )
                          : Icon(
                            _isEmailAvailable ? Icons.check : Icons.error,
                            color:
                                _isEmailAvailable ? Colors.green : Colors.red,
                          ),
                  enabledBorder: const OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.white24),
                  ),
                  focusedBorder: const OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.white70),
                  ),
                ),
                keyboardType: TextInputType.emailAddress,
                onChanged: _checkEmail,
                validator: (v) {
                  final val = v!.trim();
                  if (val.isEmpty) return 'Zorunlu';
                  if (!_emailReg.hasMatch(val))
                    return 'Geçerli bir e‑posta girin';
                  if (!_isEmailAvailable) return 'Bu e‑posta kullanılıyor';
                  return null;
                },
              ),
              const SizedBox(height: 12),

              // Şifre
              TextFormField(
                controller: _password,
                obscureText: true,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Şifre',
                  labelStyle: TextStyle(color: Colors.white70),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.white24),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.white70),
                  ),
                ),
                validator: (v) {
                  final val = v ?? '';
                  if (!_validPassword(val)) {
                    return 'En az 8 karakter, 1 büyük, 1 küçük harf ve 1 rakam';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),

              // Doğum tarihi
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
                onTap: _pickBirthDate,
              ),
              if (_birthDate != null && !_olderThan7(_birthDate!))
                const Text(
                  'Kullanıcı 7 yaşından büyük olmalı',
                  style: TextStyle(color: Colors.red),
                ),
              const SizedBox(height: 12),

              // Cinsiyet
              DropdownButtonFormField<String>(
                value: _gender,
                items: const [
                  DropdownMenuItem(value: 'Male', child: Text('Erkek')),
                  DropdownMenuItem(value: 'Female', child: Text('Kadın')),
                  DropdownMenuItem(value: 'Other', child: Text('Diğer')),
                ],
                onChanged: (v) => setState(() => _gender = v!),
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
              ),
              const SizedBox(height: 20),

              // İlerle
              ElevatedButton(
                onPressed: _goNext,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7A0C0C),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text(
                  'İlerle',
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Ortak textfield builder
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
