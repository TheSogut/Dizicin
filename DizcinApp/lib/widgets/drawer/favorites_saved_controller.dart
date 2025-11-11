import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:dizicin_new/models/post_model.dart';
import 'package:dizicin_new/services/api_service.dart';

class FavoritesSavedController with ChangeNotifier {
  final bool isFavorites;
  FavoritesSavedController({required this.isFavorites});

  final List<PostModel> posts = [];
  final List<Map<String, dynamic>> news = []; // raw maps for news cards

  int _currentPage = 1;
  bool _isLoading = false;
  bool _hasMore = true;

  bool get isLoading => _isLoading;
  bool get hasMore => _hasMore;
  int get currentPage => _currentPage;

  /// Fetch next page (6 items)
  Future<void> fetchNext() async {
    if (_isLoading || !_hasMore) return;
    _isLoading = true;
    notifyListeners();

    final endpoint = isFavorites ? "favorites/liked" : "favorites/saved";
    try {
      final res = await ApiService.get(
        endpoint,
        withAuth: true,
        queryParams: {"page": _currentPage.toString(), "pageSize": "6"},
      );

      if (res.statusCode == 200) {
        final List<dynamic> data = jsonDecode(res.body);
        if (data.isEmpty) {
          _hasMore = false;
        } else {
          for (var item in data) {
            final type = (item["type"] ?? "").toString().toLowerCase();
            if (type == "news") {
              news.add(Map<String, dynamic>.from(item));
            } else {
              try {
                posts.add(PostModel.fromJson(item));
              } catch (e) {
                final fallback = {
                  "id": item["id"] ?? item["Id"] ?? item["Id"],
                  "userId": item["userId"] ?? item["UserId"] ?? item["userID"],
                  "seriesId": item["seriesId"] ?? item["SeriesId"],
                  "seriesTitle": item["seriesTitle"] ?? item["SeriesTitle"],
                  "seriesPoster": item["seriesPoster"] ?? item["SeriesPoster"],
                  "seriesCover": item["seriesCover"] ?? item["SeriesCover"],
                  "content": item["content"] ?? item["Content"],
                  "postDate": item["postDate"] ?? item["PostDate"],
                  "username": item["username"] ?? item["Username"],
                  "userProfilePhoto": item["userProfilePhoto"] ?? item["UserProfilePhoto"],
                  "likeCount": item["likeCount"] ?? item["LikeCount"] ?? 0,
                  "commentCount": item["commentCount"] ?? item["CommentCount"] ?? 0,
                  "isLiked": item["isLiked"] ?? item["IsLiked"] ?? false,
                  "isSaved": item["isSaved"] ?? item["IsSaved"] ?? false,
                };
                posts.add(PostModel.fromJson(fallback));
              }
            }
          }

          // if returned less than pageSize, stop
          if (data.length < 6) _hasMore = false;
          _currentPage++;
        }
      } else {
        debugPrint("Favorites fetch error: ${res.statusCode} ${res.body}");
      }
    } catch (e) {
      debugPrint("Favorites fetch exception: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Reset and reload from page 1
  Future<void> refresh() async {
    posts.clear();
    news.clear();
    _currentPage = 1;
    _hasMore = true;
    await fetchNext();
  }
}
