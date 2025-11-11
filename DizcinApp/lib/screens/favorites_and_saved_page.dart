import 'package:dizicin_new/widgets/drawer/favorites_saved_controller.dart';
import 'package:dizicin_new/widgets/shared/buildPosts.dart';
import 'package:flutter/material.dart';
import 'dart:convert';

import 'package:provider/provider.dart';

class FavoritesAndSavedPage extends StatefulWidget {
  final int initialTabIndex; // 0 = Beğenilenler, 1 = Kaydedilenler
  const FavoritesAndSavedPage({super.key, this.initialTabIndex = 0});

  @override
  State<FavoritesAndSavedPage> createState() => _FavoritesAndSavedPageState();
}

class _FavoritesAndSavedPageState extends State<FavoritesAndSavedPage>
    with TickerProviderStateMixin {
  late TabController _tabController;

  late FavoritesSavedController likedController;
  late FavoritesSavedController savedController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTabIndex,
    );

    likedController = FavoritesSavedController(isFavorites: true);
    savedController = FavoritesSavedController(isFavorites: false);

    // start initial loads
    likedController.fetchNext();
    savedController.fetchNext();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Widget _buildNewsCard(Map<String, dynamic> n) {
    // n is expected to follow FeedDto JSON keys:
    final username = n["username"] ?? n["Username"] ?? "Haber";
    final profilePhoto = n["userProfilePhoto"] ?? n["UserProfilePhoto"];
    final timeAgo = n["relativeTime"] ?? n["RelativeTime"] ?? "";
    final photo = n["photo"] ?? n["Photo"];
    final content = n["content"] ?? n["Content"] ?? "";

    ImageProvider profileImage;
    if (profilePhoto != null && profilePhoto.toString().isNotEmpty) {
      try {
        profileImage = MemoryImage(base64Decode(profilePhoto));
      } catch (_) {
        profileImage = const AssetImage("assets/images/pp.jpg");
      }
    } else {
      profileImage = const AssetImage("assets/images/pp.jpg");
    }

    Widget photoWidget = const SizedBox.shrink();
    if (photo != null && photo.toString().isNotEmpty) {
      try {
        final photoBytes = base64Decode(photo);
        photoWidget = Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.memory(photoBytes, fit: BoxFit.cover),
          ),
        );
      } catch (_) {
        photoWidget = const SizedBox.shrink();
      }
    }

    return Card(
      color: Colors.grey[900],
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            leading: CircleAvatar(backgroundImage: profileImage),
            title: Text(username, style: const TextStyle(color: Colors.white)),
            subtitle: Text(
              timeAgo,
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
            trailing: IconButton(
              icon: const Icon(Icons.more_vert, color: Colors.white),
              onPressed: () {},
            ),
          ),
          if (content.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 12.0,
                vertical: 8,
              ),
              child: Text(
                content,
                style: const TextStyle(color: Colors.white70),
              ),
            ),
          if (photoWidget != const SizedBox.shrink()) photoWidget,
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.favorite_border, color: Colors.white),
                  onPressed: () {},
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.comment_outlined, color: Colors.white),
                  onPressed: () {},
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.bookmark_border, color: Colors.white),
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTab(FavoritesSavedController controller) {
    return ChangeNotifierProvider<FavoritesSavedController>.value(
      value: controller,
      child: Consumer<FavoritesSavedController>(
        builder: (context, ctrl, _) {
          // if initially loading
          if (ctrl.isLoading &&
              ctrl.currentPage == 1 &&
              ctrl.posts.isEmpty &&
              ctrl.news.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          final List<Widget> children = [];

          if (ctrl.posts.isNotEmpty) {
            children.add(
              BuildPost(initialPosts: List.from(ctrl.posts)),
            );
          }

          // News items
          for (var n in ctrl.news) {
            children.add(_buildNewsCard(n));
          }

          if (children.isEmpty && !ctrl.isLoading) {
            return const Center(
              child: Text(
                "Gösterilecek içerik yok",
                style: TextStyle(color: Colors.white70),
              ),
            );
          }

          return NotificationListener<ScrollNotification>(
            onNotification: (scrollInfo) {
              if (!ctrl.isLoading &&
                  ctrl.hasMore &&
                  scrollInfo.metrics.pixels >=
                      scrollInfo.metrics.maxScrollExtent - 8) {
                ctrl.fetchNext();
              }
              return false;
            },
            child: ListView(
              children: [
                ...children,
                if (ctrl.isLoading)
                  const Padding(
                    padding: EdgeInsets.all(12),
                    child: Center(child: CircularProgressIndicator()),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      initialIndex: widget.initialTabIndex,
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          title: const Text(
            "Koleksiyonlar",
            style: TextStyle(fontFamily: 'AbrilFatface', fontSize: 22),
          ),
          centerTitle: true,
          bottom: TabBar(
            controller: _tabController,
            tabs: const [Tab(text: "Beğenilenler"), Tab(text: "Kaydedilenler")],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [_buildTab(likedController), _buildTab(savedController)],
        ),
      ),
    );
  }
}
