import 'package:dizicin_new/screens/forgot_password_page.dart';
import 'package:flutter/material.dart';

// Daha önce yazdığın ForgotPasswordPage'i buraya import et
// import 'forgot_password_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  void _openPage(BuildContext context, Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text(
          "Ayarlar",
          style: TextStyle(
            fontFamily: "Antonio",
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.black,
        elevation: 0,
      ),
      body: ListView(
        children: [
          const SizedBox(height: 10),

          // Profil Bölümü
          const Padding(
            padding: EdgeInsets.all(12.0),
            child: Text(
              "Hesap",
              style: TextStyle(
                color: Colors.white70,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.person, color: Colors.white),
            title: const Text("Profili Düzenle", style: TextStyle(color: Colors.white)),
            onTap: () {
              // Profil düzenleme sayfasına yönlendir
            },
          ),
          ListTile(
            leading: const Icon(Icons.lock, color: Colors.white),
            title: const Text("Şifre Değiştir", style: TextStyle(color: Colors.white)),
            onTap: () {
              _openPage(context, const ForgotPasswordPage());
            },
          ),
          ListTile(
            leading: const Icon(Icons.block, color: Colors.white),
            title: const Text("Engellenen Kullanıcılar", style: TextStyle(color: Colors.white)),
            onTap: () {
              // Engellenen kullanıcılar sayfası
            },
          ),

          const Divider(color: Colors.white24),

          // Uygulama Bölümü
          const Padding(
            padding: EdgeInsets.all(12.0),
            child: Text(
              "Uygulama",
              style: TextStyle(
                color: Colors.white70,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.star_rate, color: Colors.white),
            title: const Text("Uygulamayı Değerlendir", style: TextStyle(color: Colors.white)),
            onTap: () {
              // Store linki açılabilir
            },
          ),
          ListTile(
            leading: const Icon(Icons.share, color: Colors.white),
            title: const Text("Arkadaşlarınla Paylaş", style: TextStyle(color: Colors.white)),
            onTap: () {
              // Paylaşma fonksiyonu
            },
          ),
          ListTile(
            leading: const Icon(Icons.report_problem, color: Colors.white),
            title: const Text("Problem Bildir", style: TextStyle(color: Colors.white)),
            onTap: () {
              // Problem bildir sayfası
            },
          ),
          ListTile(
            leading: const Icon(Icons.bug_report, color: Colors.white),
            title: const Text("Eksik İçerik Bildir", style: TextStyle(color: Colors.white)),
            onTap: () {
              // Eksik içerik bildir sayfası
            },
          ),

          const Divider(color: Colors.white24),

          // Sosyal Medya Bölümü
          const Padding(
            padding: EdgeInsets.all(12.0),
            child: Text(
              "Sosyal",
              style: TextStyle(
                color: Colors.white70,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.camera_alt, color: Colors.white),
            title: const Text("Instagram Hesabımızı Takip Et", style: TextStyle(color: Colors.white)),
            onTap: () {
              // Instagram linki açılabilir
            },
          ),

          const Divider(color: Colors.white24),

          // Yasal Bölüm
          const Padding(
            padding: EdgeInsets.all(12.0),
            child: Text(
              "Yasal",
              style: TextStyle(
                color: Colors.white70,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip, color: Colors.white),
            title: const Text("Gizlilik Politikası", style: TextStyle(color: Colors.white)),
            onTap: () {
              // Gizlilik politikası sayfası
            },
          ),
        ],
      ),
    );
  }
}