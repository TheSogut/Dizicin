class PostModel {
  final int id;
  final int userId;
  final int? seriesId; // Nullable
  final DateTime postDate;
  final String? relativeTime;
  final String? content;
  final String? username;
  final String? userProfilePhoto;
  final String? seriesTitle;
  final String? seriesPoster;
  final String? seriesCover;
  final String? channel;
  int postCount; // ✅ yeni alan
  int likeCount;
  int commentCount;
  bool isLiked;
  bool isSaved;

  PostModel({
    required this.id,
    required this.userId,
    this.seriesId, // Nullable
    required this.postDate,
    this.relativeTime,
    this.content,
    this.username,
    this.userProfilePhoto,
    this.seriesTitle,
    this.seriesPoster,
    this.seriesCover,
    this.channel,
    required this.postCount,
    required this.isLiked,
    required this.isSaved,
    required this.likeCount,
    required this.commentCount,
  });

  // JSON’dan nesne oluşturma (null-safe)
  factory PostModel.fromJson(Map<String, dynamic> json) {
    return PostModel(
      id: json['id'] as int,
      userId: json['userId'] as int,
      seriesId: json['seriesId'] != null ? json['seriesId'] as int : null,
      postDate: DateTime.parse(json['postDate'] as String),
      relativeTime: json['relativeTime'] as String?,
      content: json['content'] as String?,
      username: json['username'] as String?,
      userProfilePhoto: json['userProfilePhoto'] as String?,
      seriesTitle: json['seriesTitle'] as String?,
      seriesPoster: json['seriesPoster'] as String?,
      seriesCover: json['seriesCover'] as String?,
      channel: json['channel'] as String?,
      postCount: json['postCount'] != null ? json['postCount'] as int : 0,
      likeCount: json['likeCount'] != null ? json['likeCount'] as int : 0,
      commentCount:
          json['commentCount'] != null ? json['commentCount'] as int : 0,
      isLiked: json['isLiked'] != null ? json['isLiked'] as bool : false,
      isSaved: json['isSaved'] != null ? json['isSaved'] as bool : false,
    );
  }

  // Düzenleme / gönderi oluşturma için JSON’a çevirme
  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "userId": userId,
      "seriesId": seriesId,
      "content": content,
      "title": seriesTitle, // SharePostScreen’deki key ile uyumlu
      "itemId": seriesId, // SharePostScreen’deki key ile uyumlu
      "type": "series", // Veya "movie", backend’e göre
      "postDate": postDate.toIso8601String(),
      "username": username,
      "userProfilePhoto": userProfilePhoto,
      "seriesPoster": seriesPoster,
      "seriesCover": seriesCover,
      "channel": channel,
      "postCount": postCount,
      "likeCount": likeCount,
      "commentCount": commentCount,
      "isLiked": isLiked,
      "isSaved": isSaved,
    };
  }
}
