import 'dart:convert';
import 'package:dizicin_new/screens/details_page.dart';
import 'package:dizicin_new/screens/forgot_password_page.dart';
import 'package:dizicin_new/screens/google_profile_setup_screen.dart';
import 'package:dizicin_new/screens/register_page.dart';
import 'package:dizicin_new/services/api_service.dart';
import 'package:dizicin_new/services/user_service.dart';
import 'package:dizicin_new/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool passwordVisible = false;
  bool isLoading = false;

  Future<void> _login() async {
    if (usernameController.text.isEmpty || passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Lütfen kullanıcı adı ve şifre giriniz")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final response = await ApiService.post(
        "auth/login",
        {
          "username": usernameController.text.trim(),
          "password": passwordController.text.trim(),
        },
        withAuth: false,
        saveToken: true,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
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
          MaterialPageRoute(builder: (context) => CustomBottomNavExample()),
        );
      } else if (response.statusCode == 401) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Kullanıcı adı veya şifre hatalı")),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Giriş başarısız: ${response.body}")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Bağlantı hatası: $e")));
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _register() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => RegisterStepOnePage()),
    );
  }

  void _forgotPassword() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ForgotPasswordPage()),
    );
  }

  Future<void> _loginWithGoogle() async {
    try {
      final response = await AuthService().signInWithGoogleAndSendToBackend();

      if (response != null && response.statusCode == 200) {
        try {
          final data = jsonDecode(response.body);
          final bool isNewUser = data["isNewUser"] ?? false;

          if (isNewUser) {
            // Yeni kullanıcı → profil tamamlama ekranına yönlendir
            Navigator.push(
              context,
              MaterialPageRoute(
                builder:
                    (_) => GoogleProfileSetupPage(
                      email: data["email"],
                    ),
              ),
            );
          } else {
            // Kayıtlı kullanıcı → token ve bilgiler kaydedilir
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
        } catch (e) {
          debugPrint("JSON parse hatası: $e");
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Veri çözümleme hatası")),
          );
        }
      } else {
        debugPrint(
          "Google giriş başarısız. StatusCode: ${response?.statusCode}",
        );
        debugPrint("Response body: ${response?.body}");

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Google giriş hatası")));
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Google giriş başarısız: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Image(
                      image: AssetImage('assets/images/logo.png'),
                      width: 80,
                      height: 80,
                    ),
                    SizedBox(width: 10),
                    Text(
                      "Dizicin",
                      style: TextStyle(
                        fontSize: 26,
                        fontFamily: "AbrilFatface",
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 40),
                TextField(
                  controller: usernameController,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: "Kullanıcı Adı",
                    labelStyle: TextStyle(color: Colors.white70),
                    border: OutlineInputBorder(),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.white24),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.white),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    TextField(
                      controller: passwordController,
                      obscureText: !passwordVisible,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: "Şifre",
                        labelStyle: const TextStyle(color: Colors.white70),
                        border: const OutlineInputBorder(),
                        enabledBorder: const OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.white24),
                        ),
                        focusedBorder: const OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.white),
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            passwordVisible
                                ? Icons.visibility
                                : Icons.visibility_off,
                            color: Colors.white54,
                          ),
                          onPressed: () {
                            setState(() {
                              passwordVisible = !passwordVisible;
                            });
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: _forgotPassword,
                      child: const Text(
                        "Şifreni mi unuttun?",
                        style: TextStyle(fontSize: 14, color: Colors.white54),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: isLoading ? null : _login,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7A0C0C),
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  child:
                      isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                            "GİRİŞ YAP",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Oswald',
                            ),
                          ),
                ),
                const SizedBox(height: 30),
                Row(
                  children: const [
                    Expanded(child: Divider(color: Colors.white, thickness: 2)),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 25.0),
                      child: Text(
                        "YA DA",
                        style: TextStyle(
                          color: Colors.white,
                          fontFamily: "Antonio",
                          fontSize: 20,
                        ),
                      ),
                    ),
                    Expanded(child: Divider(color: Colors.white, thickness: 2)),
                  ],
                ),
                const SizedBox(height: 20),
                Center(
                  child: IconButton(
                    onPressed: _loginWithGoogle,
                    icon: Image.asset(
                      'assets/images/google_icon.png',
                      width: 40,
                      height: 40,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Hesabın yok mu? ",
                      style: TextStyle(color: Colors.white70),
                    ),
                    GestureDetector(
                      onTap: _register,
                      child: const Text(
                        "Kayıt OL",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
