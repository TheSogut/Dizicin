import 'dart:convert';
import 'package:dizicin_new/models/user_profile.dart';
import 'package:dizicin_new/screens/change_password_page.dart';
import 'package:dizicin_new/screens/settings_screen.dart';
import 'package:dizicin_new/screens/tv_screen.dart';
import 'package:dizicin_new/screens/favorites_and_saved_page.dart';
import 'package:dizicin_new/services/api_service.dart';
import 'package:dizicin_new/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CustomDrawer extends StatefulWidget {
  const CustomDrawer({super.key});

  @override
  State<CustomDrawer> createState() => _CustomDrawerState();
}

class _CustomDrawerState extends State<CustomDrawer> {
  String fullName = "";
  String username = "";
  String? profilePhoto;
  int followersCount = 0;
  int followingCount = 0;
  late UserProfile profile;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt("userId");
    debugPrint(userId.toString());
    try {
      final res = await ApiService.get("user/$userId", withAuth: true);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        profile = UserProfile.fromJson(data);
        setState(() {
          fullName = profile.fullName;
          username = profile.username;
          profilePhoto = profile.profilePhoto;
          followersCount = profile.followersCount;
          followingCount = profile.followingCount;
        });
      }
    } catch (e) {
      debugPrint("Drawer profil bilgisi alınamadı: $e");
    }
  }

  ImageProvider _getProfileImage() {
    if (profilePhoto != null && profilePhoto!.isNotEmpty) {
      try {
        return MemoryImage(base64Decode(profilePhoto!));
      } catch (_) {}
    }
    return const AssetImage("assets/images/poster_sample.jpg");
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.black87,
      child: Column(
        children: [
          // 🔹 Profil Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            color: Colors.black54,
            child: Row(
              children: [
                CircleAvatar(radius: 28, backgroundImage: _getProfileImage()),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fullName.isNotEmpty ? fullName : "Ad Soyad",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        username.isNotEmpty ? "@$username" : "@kullaniciadi",
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Text(
                            "$followersCount takipçi",
                            style: const TextStyle(
                              color: Colors.white60,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            "$followingCount takip",
                            style: const TextStyle(
                              color: Colors.white60,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.settings, color: Colors.white),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SettingsPage(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          // 🔹 Menü (Bölümler)
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildSectionTitle("Keşfet"),
                _buildDrawerItem(
                  icon: Icons.tv,
                  text: "Yayın Akışı",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const TVPage(initialTabIndex: 1),
                      ),
                    );
                  },
                ),
                _buildDrawerItem(
                  icon: Icons.bar_chart,
                  text: "Günlük Reytingler",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const TVPage(initialTabIndex: 0),
                      ),
                    );
                  },
                ),

                const Divider(color: Colors.white24),
                _buildSectionTitle("Koleksiyonlar"),
                // İKİSİ DE AYNI SAYFAYA - TAB İNDEX GÖNDERİLİYOR
                _buildDrawerItem(
                  icon: Icons.favorite,
                  text: "Beğenilenler",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (context) =>
                                const FavoritesAndSavedPage(initialTabIndex: 0),
                      ),
                    );
                  },
                ),
                _buildDrawerItem(
                  icon: Icons.bookmark,
                  text: "Kaydedilenler",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (context) =>
                                const FavoritesAndSavedPage(initialTabIndex: 1),
                      ),
                    );
                  },
                ),

                const Divider(color: Colors.white24),
                _buildSectionTitle("Premium"),
                _buildDrawerItem(
                  icon: Icons.workspace_premium,
                  text: "Dizicin Pro",
                  onTap: () {},
                ),
              ],
            ),
          ),

          // 🔹 Alt: Çıkış
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: _buildDrawerItem(
              icon: Icons.exit_to_app,
              text: "Çıkış Yap",
              onTap: () => AuthService.logout(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String text,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.white),
      title: Text(text, style: const TextStyle(color: Colors.white)),
      onTap: onTap,
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white70,
          fontSize: 13,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
