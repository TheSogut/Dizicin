import 'dart:convert';
import 'package:dizicin_new/widgets/news/news_model.dart';
import 'package:dizicin_new/widgets/shared/buildNews.dart';
import 'package:flutter/material.dart';
import 'package:dizicin_new/services/api_service.dart';

class NewsFeed extends StatefulWidget {
  final int? seriesId;
  final int? movieId;
  final int? actorId;
  final int? staffId;
  final int page;
  final int pageSize;

  // YENİ: HomeScreen gibi dışarıdan hazır haber listesi verebilmek için opsiyonel parametre
  final List<News>? initialNews;

  const NewsFeed({
    super.key,
    this.seriesId,
    this.movieId,
    this.actorId,
    this.staffId,
    this.page = 1,
    this.pageSize = 5,
    this.initialNews,
  });

  @override
  State<NewsFeed> createState() => _NewsFeedState();
}

class _NewsFeedState extends State<NewsFeed> {
  List<News> newsList = [];
  bool isLoading = true;

  // UI state
  final Map<int, bool> liked = {};
  final Map<int, bool> saved = {};
  final Map<int, int> likeCounts = {};
  final Map<int, int> commentCounts = {};

  @override
  void initState() {
    super.initState();

    // Dışarıdan hazır veri geldiyse API’ye gitmeden doğrudan kullan
    final external = widget.initialNews;
    if (external != null && external.isNotEmpty) {
      newsList = external;
      for (var n in newsList) {
        liked[n.newsId] = n.isLiked;
        saved[n.newsId] = n.isSaved;
        likeCounts[n.newsId] = n.likeCount;
        commentCounts[n.newsId] = n.commentCount;
      }
      isLoading = false;
    } else {
      // Eski akış: Parametrelere göre API’den çek
      fetchNews();
    }
  }

  Future<void> fetchNews() async {
    try {
      String endpoint;
      if (widget.actorId != null) {
        endpoint = "news/actor/${widget.actorId}";
      } else if (widget.seriesId != null) {
        endpoint = "news/series/${widget.seriesId}";
      } else if (widget.staffId != null) {
        endpoint = "news/staff/${widget.staffId}";
      } else if (widget.movieId != null) {
        endpoint = "news/movie/${widget.movieId}";
      } else {
        endpoint = "news";
      }
      debugPrint(endpoint);

      final res = await ApiService.get(
        endpoint,
        queryParams: {
          "page": widget.page.toString(),
          "pageSize": widget.pageSize.toString(),
        },
        withAuth: true,
      );

      if (res.statusCode == 200) {
        debugPrint(res.body);
        final List<dynamic> data = jsonDecode(res.body);
        final items = data.map((e) => News.fromJson(e)).toList();

        setState(() {
          newsList = items;
          for (var n in items) {
            liked[n.newsId] = n.isLiked;
            saved[n.newsId] = n.isSaved;
            likeCounts[n.newsId] = n.likeCount;
            commentCounts[n.newsId] = n.commentCount;
          }
          isLoading = false;
        });
      } else {
        throw Exception("Veri alınamadı (Status: ${res.statusCode})");
      }
    } catch (e) {
      debugPrint("Hata(fetchNews): $e");
      setState(() => isLoading = false);
    }
  }

  Future<void> toggleLike(News post) async {
    try {
      final res = await ApiService.post(
        "news/${post.newsId}/like",
        {},
        withAuth: true,
      );
      if (res.statusCode == 200) {
        setState(() {
          post.isLiked = !post.isLiked;
          post.likeCount += post.isLiked ? 1 : -1;

          liked[post.newsId] = post.isLiked;
          likeCounts[post.newsId] = post.likeCount;
        });
      } else {
        _showSnack("Beğeni güncellenemedi (status: ${res.statusCode})");
      }
    } catch (e) {
      _showSnack("Beğeni güncellenemedi");
    }
  }

  Future<void> toggleSave(News post) async {
    try {
      final res = await ApiService.post(
        "news/${post.newsId}/save",
        {},
        withAuth: true,
      );
      if (res.statusCode == 200) {
        setState(() {
          post.isSaved = !post.isSaved;
          saved[post.newsId] = post.isSaved;
        });
      } else {
        _showSnack("Kaydetme güncellenemedi (status: ${res.statusCode})");
      }
    } catch (e) {
      _showSnack("Kaydetme güncellenemedi");
    }
  }

  Future<void> addComment(News post, String message) async {
    try {
      final res = await ApiService.post(
        "comments/news/${post.newsId}/comment",
        {"message": message},
        withAuth: true,
      );
      if (res.statusCode == 200) {
        setState(() {
          post.commentCount += 1;
          commentCounts[post.newsId] = post.commentCount;
        });
      } else {
        _showSnack("Yorum eklenemedi (status: ${res.statusCode})");
      }
    } catch (e) {
      _showSnack("Yorum eklenemedi");
    }
  }

  void openCommentSheet(News post) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.grey[900],
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return CommentSheet(
          post: post,
          onCommentAdded: () {
            setState(() {
              post.commentCount += 1;
              commentCounts[post.newsId] = post.commentCount;
            });
          },
        );
      },
    );
  }

  void _showSnack(String msg) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger != null) {
      messenger.showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (newsList.isEmpty) {
      return const Center(
        child: Text(
          "Henüz haber yok.",
          style: TextStyle(color: Colors.white70),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: newsList.length,
      itemBuilder: (context, index) {
        final news = newsList[index];
        return buildTextPost(
          context: context,
          news: news,
          isLiked: liked[news.newsId] ?? news.isLiked,
          isSaved: saved[news.newsId] ?? news.isSaved,
          likeCount: likeCounts[news.newsId] ?? news.likeCount,
          commentCount: commentCounts[news.newsId] ?? news.commentCount,
          onLike: () => toggleLike(news),
          onComment: () => openCommentSheet(news),
          onSave: () => toggleSave(news),
        );
      },
    );
  }
}

class CommentSheet extends StatefulWidget {
  final News post;
  final VoidCallback? onCommentAdded;

  const CommentSheet({super.key, required this.post, this.onCommentAdded});

  @override
  State<CommentSheet> createState() => _CommentSheetState();
}

class _CommentSheetState extends State<CommentSheet> {
  final TextEditingController controller = TextEditingController();
  final ScrollController scrollController = ScrollController();

  bool isLoading = true;
  List<dynamic> comments = [];
  bool isSending = false;

  @override
  void initState() {
    super.initState();
    _fetchComments(); // Yalnızca ilk açılışta çağrılır
  }

  Future<void> _fetchComments() async {
    try {
      final res = await ApiService.get(
        "comments/news/${widget.post.newsId}",
        withAuth: true,
      );
      if (res.statusCode == 200) {
        setState(() {
          comments = jsonDecode(res.body);
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  Future<void> _sendComment() async {
    final text = controller.text.trim();
    if (text.isEmpty || isSending) return;

    setState(() => isSending = true);
    try {
      final res = await ApiService.post(
        "comments/news/${widget.post.newsId}/comment",
        {"message": text},
        withAuth: true,
      );
      if (res.statusCode == 200) {
        controller.clear();

        // Listeyi yeniden çekmek yerine optimistik ekleme
        setState(() {
          comments.insert(0, {
            "avatarUrl": null,
            "username": "Sen",
            "message": text,
            "createdAt": DateTime.now().toIso8601String(),
          });
        });

        // Üst widget’a haber ver
        widget.onCommentAdded?.call();
      } else {
        _showSnack("Yorum eklenemedi (status: ${res.statusCode})");
      }
    } catch (e) {
      _showSnack("Yorum eklenemedi");
    } finally {
      if (mounted) setState(() => isSending = false);
    }
  }

  ImageProvider _safeAvatarProvider(String? base64Avatar) {
    if (base64Avatar == null || base64Avatar.isEmpty) {
      return const AssetImage("assets/images/pp.jpg");
    }
    try {
      return MemoryImage(base64Decode(base64Avatar));
    } catch (_) {
      return const AssetImage("assets/images/pp.jpg");
    }
  }

  void _showSnack(String msg) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger != null) {
      messenger.showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.8,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (_, sheetController) {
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
              child:
                  isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : ListView.builder(
                        controller: sheetController,
                        itemCount: comments.length,
                        itemBuilder: (context, index) {
                          final comment = comments[index];
                          final avatar = comment["avatarUrl"]?.toString();
                          final username =
                              (comment["username"] ?? "Kullanıcı").toString();
                          final message = (comment["message"] ?? "").toString();
                          final createdAt = comment["createdAt"]?.toString();

                          return ListTile(
                            leading: CircleAvatar(
                              backgroundImage: _safeAvatarProvider(avatar),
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
                              (createdAt != null && createdAt.length >= 10)
                                  ? createdAt.substring(0, 10)
                                  : "",
                              style: const TextStyle(
                                fontSize: 10,
                                color: Colors.white54,
                              ),
                            ),
                          );
                        },
                      ),
            ),
            SafeArea(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: Colors.grey[700]!)),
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
                      icon:
                          isSending
                              ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                              : const Icon(Icons.send, color: Colors.blue),
                      onPressed: isSending ? null : _sendComment,
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
