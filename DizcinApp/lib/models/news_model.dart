class NewsDto {
  final int id;
  final String username;
  final String? profilePhoto;
  final String? photo;
  final String? content;
  final String timeAgo;
  bool isLiked;
  bool isSaved;
  int likeCount;
  int commentCount;

  NewsDto({
    required this.id,
    required this.username,
    this.profilePhoto,
    this.photo,
    this.content,
    required this.timeAgo,
    this.isLiked = false,
    this.isSaved = false,
    this.likeCount = 0,
    this.commentCount = 0,
  });

  factory NewsDto.fromJson(Map<String, dynamic> json) {
    return NewsDto(
      id: json["id"],
      username: json["username"] ?? "Kullanıcı",
      profilePhoto: json["profilePhoto"],
      photo: json["photo"],
      content: json["content"],
      timeAgo: json["timeAgo"] ?? "",
      isLiked: json["isLiked"] ?? false,
      isSaved: json["isSaved"] ?? false,
      likeCount: json["likeCount"] ?? 0,
      commentCount: json["commentCount"] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "username": username,
      "profilePhoto": profilePhoto,
      "photo": photo,
      "content": content,
      "timeAgo": timeAgo,
      "isLiked": isLiked,
      "isSaved": isSaved,
      "likeCount": likeCount,
      "commentCount": commentCount,
    };
  }
}
