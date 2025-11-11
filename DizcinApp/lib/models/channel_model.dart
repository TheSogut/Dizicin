class ChannelDetail {
  final int id;
  final String channelName;
  final DateTime? foundationDate;
  final String? period;
  final String? profilePhoto;
  final String? coverPhoto;
  final int seriesCount;
  final int followersCount;
  final String? about;

  ChannelDetail({
    required this.id,
    required this.channelName,
    this.foundationDate,
    this.period,
    this.profilePhoto,
    this.coverPhoto,
    required this.seriesCount,
    required this.followersCount,
    this.about,
  });

  factory ChannelDetail.fromJson(Map<String, dynamic> json) {
    return ChannelDetail(
      id: (json['id'] as num).toInt(),
      channelName: json['channelName'] ?? '',
      foundationDate: json['foundationDate'] != null
          ? DateTime.tryParse(json['foundationDate'])
          : null,
      period: json['period'],
      profilePhoto: json['profilePhoto'],
      coverPhoto: json['coverPhoto'],
      seriesCount: (json['seriesCount'] as num?)?.toInt() ?? 0,
      followersCount: (json['followersCount'] as num?)?.toInt() ?? 0,
      about: json['about'],
    );
  }
}