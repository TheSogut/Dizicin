class UserProfile {
  final int userId;
  final String fullName;
  final String username;
  final String? profilePhoto;
  final String? coverPhoto;
  final String? biography;
  final String registerDateFormatted;
  final String email;
  final String gender;
  final int followersCount;
  final int followingCount;
  final bool isFollowing;

  UserProfile({
    required this.userId,
    required this.fullName,
    required this.username,
    this.profilePhoto,
    this.coverPhoto,
    this.biography,
    required this.registerDateFormatted,
    required this.followersCount,
    required this.followingCount,
    required this.email,
    required this.gender,
    required this.isFollowing,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      userId: (json['userId'] as num?)?.toInt() ?? 0,
      fullName: json['fullName']?.toString() ?? "",
      username: json['username']?.toString() ?? "",
      profilePhoto: json['profilePhoto'] as String?,
      coverPhoto: json['coverPhoto'] as String?,
      biography: json['biography'] as String?,
      registerDateFormatted: json['registerDateFormatted']?.toString() ?? "",
      followersCount: (json['followersCount'] as num?)?.toInt() ?? 0,
      followingCount: (json['followingCount'] as num?)?.toInt() ?? 0,
      email: json['email'],
      gender: json['gender'],
      isFollowing: json['isFollowing'],
    );
  }
}
