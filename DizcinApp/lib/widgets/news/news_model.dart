class News {
  final int newsId;
  final String username;
  final String? profilePhoto;
  final String? content;
  final String? photo;
  final String timeAgo;
  int likeCount;
  int commentCount;
  bool isLiked;
  bool isSaved;

  News({
    required this.newsId,
    required this.username,
    this.profilePhoto,
    this.content,
    this.photo,
    required this.timeAgo,
    required this.isLiked,
    required this.isSaved,
    required this.likeCount,
    required this.commentCount,
  });

  factory News.fromJson(Map<String, dynamic> json) {
    return News(
      newsId: json['id'] ?? 0,
      username: json['username'] ?? "Bilinmeyen Kullanıcı",
      profilePhoto: json['profilePhoto'],
      content: json['content'] ?? "",
      photo: json['photo'],
      timeAgo: json['relativeTime'] ?? "",
      likeCount: json['likeCount'] ?? 0,
      commentCount: json['commentCount'] ?? 0,
      isLiked: json['isLiked'] ?? false,
      isSaved: json['isSaved'] ?? false,
    );
  }
}
