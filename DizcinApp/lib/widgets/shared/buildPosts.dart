import 'dart:convert';
import 'package:dizicin_new/screens/others_profile_screen.dart';
import 'package:dizicin_new/screens/share_post_screen.dart';
import 'package:flutter/material.dart';
import 'package:dizicin_new/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/post_model.dart';
import '../../screens/movie_profile_screen.dart';
import '../../screens/serie_profile_screen.dart';
import 'buildTag.dart';

class BuildPost extends StatefulWidget {
  final int? seriesId;
  final int? movieId;
  final int? userId;
  final int? movies;
  final int? series;

  // ✅ Yeni: Dışarıdan hazır post listesi
  final List<PostModel>? initialPosts;

  const BuildPost({
    super.key,
    this.seriesId,
    this.userId,
    this.movieId,
    this.movies,
    this.series,
    this.initialPosts,
  });

  @override
  State<BuildPost> createState() => _BuildPostState();
}

class _BuildPostState extends State<BuildPost> {
  List<PostModel> posts = [];
  int currentPage = 1;
  bool isLoading = false;
  bool hasMore = true;
  int? currentUserId;

  @override
  void initState() {
    super.initState();
    _loadCurrentUserId();

    // ✅ Eğer dışarıdan veri geldiyse API'ye gitmeden kullan
    if (widget.initialPosts != null && widget.initialPosts!.isNotEmpty) {
      posts = widget.initialPosts!;
      posts.sort((a, b) => b.postDate.compareTo(a.postDate));
      hasMore = false; // dışarıdan gelen veri için sayfalama yok
    } else {
      fetchPosts();
    }
  }

  Future<void> fetchPosts() async {
    if (isLoading || !hasMore) return;

    setState(() => isLoading = true);

    String endpoint = "posts";
    if (widget.userId != null) {
      endpoint = "posts/user/${widget.userId}/posts";
    } else if (widget.seriesId != null) {
      endpoint = "posts/series/${widget.seriesId}";
    } else if (widget.movieId != null) {
      endpoint = "posts/movie/${widget.movieId}";
    } else if (widget.movies != null) {
      endpoint = "posts/movies";
    } else if (widget.series != null) {
      endpoint = "posts/series";
    }

    final res = await ApiService.get(
      endpoint,
      queryParams: {"page": currentPage.toString(), "pageSize": "5"},
      withAuth: true,
    );

    if (res.statusCode == 200) {
      final List<dynamic> data = jsonDecode(res.body);
      final fetchedPosts = data.map((e) => PostModel.fromJson(e)).toList();

      setState(() {
        posts.addAll(fetchedPosts);
        posts.sort((a, b) => b.postDate.compareTo(a.postDate));
        if (fetchedPosts.length < 5) hasMore = false;
      });
    } else {
      debugPrint("Hata: ${res.statusCode} - ${res.body}");
    }

    currentPage++;
    setState(() => isLoading = false);
  }

  Future<void> _loadCurrentUserId() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getInt("userId");
    if (id != null) {
      setState(() {
        currentUserId = id;
      });
    }
  }

  Future<void> toggleLike(PostModel post) async {
    final res = await ApiService.post(
      "posts/${post.id}/like",
      {},
      withAuth: true,
    );
    if (res.statusCode == 200) {
      setState(() {
        post.isLiked = !post.isLiked;
        post.likeCount += post.isLiked ? 1 : -1;
      });
    }
  }

  Future<void> toggleSave(PostModel post) async {
    final res = await ApiService.post(
      "posts/${post.id}/save",
      {},
      withAuth: true,
    );
    if (res.statusCode == 200) {
      setState(() {
        post.isSaved = !post.isSaved;
      });
    }
  }

  Future<void> addComment(PostModel post, String message) async {
    final res = await ApiService.post("comments/post/${post.id}/comment", {
      "message": message,
    }, withAuth: true);
    if (res.statusCode == 200) {
      setState(() {
        post.commentCount += 1;
      });
    }
  }

  void openCommentSheet(PostModel post) {
    final TextEditingController controller = TextEditingController();
    List<dynamic>? comments;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.grey[900],
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.8,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          builder: (_, scrollController) {
            return StatefulBuilder(
              builder: (context, setModalState) {
                Future<void> fetchComments() async {
                  final res = await ApiService.get(
                    "comments/post/${post.id}",
                    withAuth: true,
                  );
                  if (res.statusCode == 200) {
                    setModalState(() {
                      comments = jsonDecode(res.body);
                    });
                  }
                }

                if (comments == null) {
                  fetchComments();
                }

                return Column(
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 8, bottom: 12),
                      height: 4,
                      width: 40,
                      decoration: BoxDecoration(
                        color: Colors.grey[600],
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    Expanded(
                      child: () {
                        if (comments == null) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        } else if (comments!.isEmpty) {
                          return const Center(
                            child: Text(
                              "Henüz yorum yok",
                              style: TextStyle(color: Colors.white70),
                            ),
                          );
                        } else {
                          return ListView.builder(
                            controller: scrollController,
                            itemCount: comments!.length,
                            itemBuilder: (context, index) {
                              final comment = comments![index];
                              final avatar = comment["avatarUrl"]?.toString();
                              final username =
                                  comment["username"] ?? "Kullanıcı";
                              final message = comment["message"] ?? "";
                              final createdAt =
                                  comment["createdAt"]?.toString();
                              return ListTile(
                                leading: CircleAvatar(
                                  backgroundImage:
                                      (avatar != null && avatar.isNotEmpty)
                                          ? MemoryImage(base64Decode(avatar))
                                          : const AssetImage(
                                                "assets/images/pp.jpg",
                                              )
                                              as ImageProvider,
                                ),
                                title: Text(
                                  username,
                                  style: const TextStyle(color: Colors.white),
                                ),
                                subtitle: Text(
                                  message,
                                  style: const TextStyle(color: Colors.white70),
                                ),
                                trailing: Text(
                                  createdAt != null && createdAt.length >= 10
                                      ? createdAt.substring(0, 10)
                                      : "",
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: Colors.white54,
                                  ),
                                ),
                              );
                            },
                          );
                        }
                      }(),
                    ),
                    SafeArea(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          border: Border(
                            top: BorderSide(color: Colors.grey[700]!),
                          ),
                          color: Colors.grey[850],
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: controller,
                                style: const TextStyle(color: Colors.white),
                                decoration: const InputDecoration(
                                  hintText: "Yorum ekle...",
                                  hintStyle: TextStyle(color: Colors.white54),
                                  border: InputBorder.none,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.send, color: Colors.blue),
                              onPressed: () async {
                                final text = controller.text.trim();
                                if (text.isNotEmpty) {
                                  await addComment(post, text);
                                  controller.clear();
                                  await fetchComments();
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: (scrollInfo) {
        if (!isLoading &&
            hasMore &&
            scrollInfo.metrics.pixels == scrollInfo.metrics.maxScrollExtent) {
          fetchPosts();
        }
        return false;
      },
      child: ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: posts.length + (hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == posts.length) {
            return const Padding(
              padding: EdgeInsets.all(8.0),
              child: Center(child: CircularProgressIndicator()),
            );
          }

          final post = posts[index];
          final isMovie = post.channel?.toLowerCase() == "film";

          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (context) =>
                          isMovie
                              ? MovieDetailScreen(movieId: post.seriesId!)
                              : SeriesDetailScreen(seriesId: post.seriesId!),
                ),
              );
            },
            child: Card(
              color: Colors.grey[900],
              margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (_) => OthersProfileScreen(userId: post.userId),
                        ),
                      );
                    },
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundImage:
                            post.userProfilePhoto != null
                                ? MemoryImage(
                                  base64Decode(post.userProfilePhoto!),
                                )
                                : const AssetImage("assets/images/pp.jpg")
                                    as ImageProvider,
                      ),
                      title: Text(
                        post.username ?? "Kullanıcı",
                        style: const TextStyle(color: Colors.white),
                      ),
                      subtitle: Text(
                        "${post.relativeTime}",
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.more_vert, color: Colors.white),
                        onPressed: () {
                          if (currentUserId == null) return;
                          final bool isOwner = post.userId == currentUserId;

                          showModalBottomSheet(
                            context: context,
                            builder: (context) {
                              return SafeArea(
                                child: Wrap(
                                  children: [
                                    if (isOwner) ...[
                                      ListTile(
                                        leading: const Icon(Icons.edit),
                                        title: const Text('Düzenle'),
                                        onTap: () {
                                          Navigator.pop(context);
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder:
                                                  (context) => SharePostScreen(
                                                    postToEdit: post.toJson(),
                                                  ),
                                            ),
                                          ).then((_) {
                                            setState(() {});
                                          });
                                        },
                                      ),
                                      ListTile(
                                        leading: const Icon(
                                          Icons.delete,
                                          color: Colors.red,
                                        ),
                                        title: const Text('Sil'),
                                        onTap: () async {
                                          Navigator.pop(context);
                                          final res = await ApiService.delete(
                                            "posts/${post.id}",
                                            withAuth: true,
                                          );
                                          if (res.statusCode == 200) {
                                            setState(() {
                                              posts.remove(post);
                                            });
                                          } else {
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                  "Post silinemedi",
                                                ),
                                              ),
                                            );
                                          }
                                        },
                                      ),
                                    ] else ...[
                                      ListTile(
                                        leading: const Icon(
                                          Icons.flag,
                                          color: Colors.orange,
                                        ),
                                        title: const Text('Şikayet Et'),
                                        onTap: () async {
                                          Navigator.pop(context);
                                          final TextEditingController
                                          reasonController =
                                              TextEditingController();
                                          showDialog(
                                            context: context,
                                            builder: (context) {
                                              return AlertDialog(
                                                title: const Text(
                                                  "Şikayet Nedeni",
                                                ),
                                                content: TextField(
                                                  controller: reasonController,
                                                  decoration:
                                                      const InputDecoration(
                                                        hintText: "Sebep girin",
                                                      ),
                                                ),
                                                actions: [
                                                  TextButton(
                                                    child: const Text("İptal"),
                                                    onPressed:
                                                        () => Navigator.pop(
                                                          context,
                                                        ),
                                                  ),
                                                  TextButton(
                                                    child: const Text("Gönder"),
                                                    onPressed: () async {
                                                      final reason =
                                                          reasonController.text
                                                              .trim();
                                                      if (reason.isEmpty) {
                                                        return;
                                                      }
                                                      final res =
                                                          await ApiService.post(
                                                            "posts/${post.id}/report",
                                                            {"reason": reason},
                                                            withAuth: true,
                                                          );
                                                      Navigator.pop(context);
                                                      if (res.statusCode ==
                                                          200) {
                                                        ScaffoldMessenger.of(
                                                          context,
                                                        ).showSnackBar(
                                                          const SnackBar(
                                                            content: Text(
                                                              "Şikayet gönderildi",
                                                            ),
                                                          ),
                                                        );
                                                      }
                                                    },
                                                  ),
                                                ],
                                              );
                                            },
                                          );
                                        },
                                      ),
                                    ],
                                  ],
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ),
                  Stack(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        height: 175,
                        child:
                            post.seriesCover != null
                                ? Image.memory(
                                  base64Decode(post.seriesCover!),
                                  fit: BoxFit.cover,
                                )
                                : Image.asset(
                                  "assets/images/post_sample.jpg",
                                  fit: BoxFit.cover,
                                ),
                      ),
                      Positioned(
                        left: 15,
                        top: 15,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child:
                              post.seriesPoster != null
                                  ? Image.memory(
                                    base64Decode(post.seriesPoster!),
                                    width: 80,
                                    height: 120,
                                    fit: BoxFit.cover,
                                  )
                                  : Image.asset(
                                    "assets/images/poster_sample.jpg",
                                    width: 80,
                                    height: 120,
                                    fit: BoxFit.cover,
                                  ),
                        ),
                      ),
                      Positioned(
                        top: 20,
                        left: 110,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              constraints: const BoxConstraints(maxWidth: 240),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  post.seriesTitle ?? "Başlık",
                                  style: const TextStyle(
                                    fontFamily: 'Antonio',
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    fontSize: 25,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                buildTag(post.channel ?? "Kanal"),
                                const SizedBox(width: 8),
                                buildTag("${post.postDate.year}"),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        bottom: 10,
                        right: 10,
                        child: buildTag("${post.postCount} Gönderi"),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      children: [
                        IconButton(
                          icon: Icon(
                            post.isLiked
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: Colors.white,
                          ),
                          onPressed: () => toggleLike(post),
                        ),
                        Text(
                          "${post.likeCount}",
                          style: const TextStyle(color: Colors.white),
                        ),
                        const SizedBox(width: 16),
                        IconButton(
                          icon: const Icon(
                            Icons.comment_outlined,
                            color: Colors.white,
                          ),
                          onPressed: () => openCommentSheet(post),
                        ),
                        Text(
                          "${post.commentCount}",
                          style: const TextStyle(color: Colors.white),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: Icon(
                            post.isSaved
                                ? Icons.bookmark
                                : Icons.bookmark_border,
                            color: Colors.white,
                          ),
                          onPressed: () => toggleSave(post),
                        ),
                      ],
                    ),
                  ),
                  if (post.content != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12.0,
                        vertical: 8,
                      ),
                      child: Text(
                        post.content!,
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
