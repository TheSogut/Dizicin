import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:dizicin_new/services/api_service.dart';

class FollowScreen extends StatefulWidget {
  final int userId;
  final int initialIndex; // 0 = takipçi, 1 = takip edilen

  const FollowScreen({super.key, required this.userId, this.initialIndex = 0});

  @override
  State<FollowScreen> createState() => _FollowScreenState();
}

class _FollowScreenState extends State<FollowScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<dynamic> followers = [];
  List<dynamic> following = [];
  bool isLoadingFollowers = true;
  bool isLoadingFollowing = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialIndex,
    );
    fetchFollowers();
    fetchFollowing();
  }

  Future<void> fetchFollowers() async {
    try {
      final res = await ApiService.get(
        "users/${widget.userId}/followers",
        withAuth: true,
      );
      debugPrint("Followers status: ${res.statusCode}");
      debugPrint("Followers body: ${res.body}");
      if (res.statusCode == 200) {
        setState(() {
          followers = jsonDecode(res.body);
          isLoadingFollowers = false;
        });
      }
    } catch (e) {
      debugPrint("Followers error: $e");
    }
  }

  Future<void> fetchFollowing() async {
    final res = await ApiService.get(
      "users/${widget.userId}/following",
      withAuth: true,
    );
    if (res.statusCode == 200) {
      setState(() {
        following = jsonDecode(res.body);
        isLoadingFollowing = false;
      });
    }
  }

  Widget buildUserTile(dynamic user) {
    return ListTile(
      leading: CircleAvatar(
        backgroundImage:
            user["profilePhoto"] != null
                ? MemoryImage(base64Decode(user["profilePhoto"]))
                : const AssetImage("assets/images/pp.jpg") as ImageProvider,
      ),
      title: Text(user["username"] ?? "Kullanıcı"),
      subtitle: Text(user["fullName"] ?? ""),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("Takipler", style: TextStyle(fontFamily: "Antonio")),
        backgroundColor: Colors.black,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [Tab(text: "Takipçiler"), Tab(text: "Takip Edilenler")],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          isLoadingFollowers
              ? const Center(child: CircularProgressIndicator())
              : ListView.builder(
                itemCount: followers.length,
                itemBuilder:
                    (context, index) => buildUserTile(followers[index]),
              ),
          isLoadingFollowing
              ? const Center(child: CircularProgressIndicator())
              : ListView.builder(
                itemCount: following.length,
                itemBuilder:
                    (context, index) => buildUserTile(following[index]),
              ),
        ],
      ),
    );
  }
}
