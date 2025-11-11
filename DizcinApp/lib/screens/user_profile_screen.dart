import 'dart:convert';
import 'package:dizicin_new/screens/follow_screen.dart';
import 'package:dizicin_new/screens/movie_profile_screen.dart';
import 'package:dizicin_new/screens/pofile_edit_page.dart';
import 'package:dizicin_new/screens/share_post_screen.dart';
import 'package:dizicin_new/screens/watch_status_content_screen.dart';
import 'package:dizicin_new/services/api_service.dart';
import 'package:dizicin_new/services/movies_service.dart';
import 'package:dizicin_new/services/serieslist_service.dart';
import 'package:dizicin_new/widgets/shared/customDrawer.dart';
import 'package:dizicin_new/widgets/userProfile/buildHorizontalList.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dizicin_new/models/user_profile.dart';
import 'package:dizicin_new/screens/serie_profile_screen.dart';
import 'package:dizicin_new/widgets/shared/buildPosts.dart';
import 'package:dizicin_new/models/series_group_model.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  String selectedTab = "posts";
  late UserProfile profile;
  late ImageProvider profileImage;
  late ImageProvider coverImage;
  late Future<List<SeriesGroupModel>> futureGroupedSeries;
  late Future<List<SeriesGroupModel>> futureGroupedFilms;
  int? _userId;

  final _seriesService = SeriesListService();
  final _moviesService = MovieService();

  @override
  void initState() {
    super.initState();
    _loadProfileAndImages();
  }

  Future<void> _loadProfileAndImages() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt("userId");
    if (userId == null) return;

    final response = await ApiService.get(
      "user/$userId",
      withAuth: true, // Token otomatik eklenecek
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      profile = UserProfile.fromJson(data);
      _userId = userId;

      profileImage =
          profile.profilePhoto != null && profile.profilePhoto!.isNotEmpty
              ? MemoryImage(base64Decode(profile.profilePhoto!))
              : const AssetImage("assets/images/pp.jpg");

      coverImage =
          profile.coverPhoto != null && profile.coverPhoto!.isNotEmpty
              ? MemoryImage(base64Decode(profile.coverPhoto!))
              : const AssetImage("assets/images/cover.jpg");

      futureGroupedSeries = _seriesService.getUserSeriesGrouped(userId);
      futureGroupedFilms = _moviesService.getUserFilmsGrouped(userId);

      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    if (_userId == null) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      drawer: CustomDrawer(),
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: Builder(
          builder: (context) {
            return IconButton(
              icon: const Icon(Icons.menu, color: Colors.white),
              onPressed: () {
                Scaffold.of(context).openDrawer();
              },
            );
          },
        ),
        title: Text(
          profile.username,
          style: const TextStyle(color: Colors.white, fontFamily: 'Oswald'),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildCoverPhoto(),
            _buildProfileHeader(),
            _buildBiographyAndTabs(),
          ],
        ),
      ),
    );
  }

  Widget _buildCoverPhoto() {
    return Container(
      height: 125,
      width: double.infinity,
      decoration: BoxDecoration(
        image: DecorationImage(image: coverImage, fit: BoxFit.cover),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start, // Dikey hizalama yukarıdan başlasın
        children: [
          Transform.translate(
            offset: const Offset(0, -45),
            child: CircleAvatar(radius: 55, backgroundImage: profileImage),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(
                  profile.fullName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontFamily: 'Antonio',
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.query_builder,
                      size: 10,
                      color: Colors.white70,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      "Joined ${profile.registerDateFormatted}",
                      style: const TextStyle(
                        fontFamily: 'Oswald',
                        color: Colors.white70,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Row(
            children: [
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (_) => FollowScreen(
                            userId: _userId!, // kendi profil ID’si
                            initialIndex: 0, // 0 = Takipçi sekmesi
                          ),
                    ),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: Column(
                    children: [
                      Text(
                        "${profile.followersCount}",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontFamily: 'Antonio',
                        ),
                      ),
                      const Text(
                        "Takipçi",
                        style: TextStyle(
                          fontFamily: 'Antonio',
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 20),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (_) => FollowScreen(
                            userId: _userId!,
                            initialIndex: 1, // 1 = Takip edilen sekmesi
                          ),
                    ),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.only(top: 5.0),
                  child: Column(
                    children: [
                      Text(
                        "${profile.followingCount}",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontFamily: 'Antonio',
                        ),
                      ),
                      const Text(
                        "Takip Edilen",
                        style: TextStyle(
                          fontFamily: 'Antonio',
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBiographyAndTabs() {
    return Transform.translate(
      offset: const Offset(0, -15),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Text(
              textAlign: TextAlign.left,
              profile.biography ?? "",
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: SizedBox(
              width: double.infinity,
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => SharePostScreen()),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        side: const BorderSide(color: Colors.white, width: 1),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        "GÖNDERİ EKLE",
                        style: TextStyle(
                          color: Colors.white,
                          fontFamily: 'Oswald',
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12), // butonlar arası boşluk
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        final updated = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProfileEditPage(profile: profile),
                          ),
                        );

                        if (updated == true) {
                          // Profil güncellendiyse yeniden yükle
                          await _loadProfileAndImages();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        side: const BorderSide(color: Colors.white, width: 1),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        "PROFİLİ DÜZENLE",
                        style: TextStyle(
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
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildTab("Gönderi", "posts"),
              _buildTab("Dizi", "series"),
              _buildTab("Film", "movies"),
            ],
          ),
          const SizedBox(height: 20),
          if (selectedTab == "posts") BuildPost(userId: _userId!),
          if (selectedTab == "series") _buildSeriesGrouped(),
          if (selectedTab == "movies") _buildMoviesGrouped(),
        ],
      ),
    );
  }

  Widget _buildTab(String title, String key) {
    final active = selectedTab == key;
    return GestureDetector(
      onTap: () => setState(() => selectedTab = key),
      child: Column(
        children: [
          Text(
            title,
            style: TextStyle(
              color: active ? Colors.white : Colors.white54,
              fontFamily: 'Antonio',
              fontWeight: active ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          if (active)
            Container(
              margin: const EdgeInsets.only(top: 4),
              height: 2,
              width: 40,
              color: Colors.white,
            ),
        ],
      ),
    );
  }

  Widget _buildMoviesGrouped() {
    return FutureBuilder<List<SeriesGroupModel>>(
      future: futureGroupedFilms,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              "Hata: ${snap.error}",
              style: const TextStyle(color: Colors.white),
            ),
          );
        }

        final groups = snap.data ?? [];
        if (groups.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              "Henüz eklenmiş film bulunmuyor",
              style: TextStyle(color: Colors.white),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children:
              groups.map((group) {
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (_) => WatchStatusContentScreen(
                              userId: _userId!,
                              type: "movies",
                              statusId: group.statusId,
                              statusName: group.status,
                            ),
                      ),
                    );
                  },
                  child: buildSeriesHorizontalList(
                    title: group.status,
                    items: group.items,
                    onItemTap: (movie) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => MovieDetailScreen(movieId: movie.id),
                        ),
                      );
                    },
                  ),
                );
              }).toList(),
        );
      },
    );
  }

  Widget _buildSeriesGrouped() {
    return FutureBuilder<List<SeriesGroupModel>>(
      future: futureGroupedSeries,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              "Hata: ${snap.error}",
              style: const TextStyle(color: Colors.white),
            ),
          );
        }

        final groups = snap.data ?? [];
        if (groups.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              "Henüz eklenmiş dizi bulunmuyor",
              style: TextStyle(color: Colors.white),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children:
              groups.map((group) {
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (_) => WatchStatusContentScreen(
                              userId: _userId!,
                              type: "series",
                              statusId: group.statusId,
                              statusName: group.status,
                            ),
                      ),
                    );
                  },
                  child: buildSeriesHorizontalList(
                    title: group.status,
                    items: group.items,
                    onItemTap: (series) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (_) => SeriesDetailScreen(seriesId: series.id),
                        ),
                      );
                    },
                  ),
                );
              }).toList(),
        );
      },
    );
  }
}
