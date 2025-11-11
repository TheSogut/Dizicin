import 'dart:convert';
import 'package:dizicin_new/screens/follow_screen.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dizicin_new/models/user_profile.dart';
import 'package:dizicin_new/models/series_group_model.dart';
import 'package:dizicin_new/screens/movie_profile_screen.dart';
import 'package:dizicin_new/screens/serie_profile_screen.dart';
import 'package:dizicin_new/services/api_service.dart';
import 'package:dizicin_new/services/movies_service.dart';
import 'package:dizicin_new/services/serieslist_service.dart';
import 'package:dizicin_new/widgets/shared/buildPosts.dart';
import 'package:dizicin_new/widgets/userProfile/buildHorizontalList.dart';
import 'package:dizicin_new/widgets/userProfile/followButton.dart';

class OthersProfileScreen extends StatefulWidget {
  final int userId;
  const OthersProfileScreen({super.key, required this.userId});

  @override
  State<OthersProfileScreen> createState() => _OthersProfileScreenState();
}

class _OthersProfileScreenState extends State<OthersProfileScreen>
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
  int? _currentUserId;

  final _seriesService = SeriesListService();
  final _moviesService = MovieService();

  @override
  void initState() {
    super.initState();
    _loadCurrentUserId();
    _loadProfileAndImages();
  }

  Future<void> _loadCurrentUserId() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt("userId");
    setState(() {
      _currentUserId = userId;
    });
  }

  Future<void> _loadProfileAndImages() async {
    final userId = widget.userId;
    final response = await ApiService.get("user/$userId", withAuth: true);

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

    if (_userId == null || _currentUserId == null) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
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
                            userId: widget.userId, // kendi profil ID’si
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
                            userId: widget.userId,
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

          if (_userId != null &&
              _currentUserId != null &&
              _currentUserId != _userId)
            FollowButton(
              currentUserId: _currentUserId!,
              targetUserId: _userId!,
              isInitiallyFollowing: profile.isFollowing,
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
          if (selectedTab == "movies") _buildMoviesPlaceholder(),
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
                return buildSeriesHorizontalList(
                  title: group.status,
                  items: group.items,
                  onItemTap: (series) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SeriesDetailScreen(seriesId: series.id),
                      ),
                    );
                  },
                );
              }).toList(),
        );
      },
    );
  }

  Widget _buildMoviesPlaceholder() {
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
                return buildSeriesHorizontalList(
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
                );
              }).toList(),
        );
      },
    );
  }
}
